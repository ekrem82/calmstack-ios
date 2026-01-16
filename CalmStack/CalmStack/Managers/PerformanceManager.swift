//
//  PerformanceManager.swift
//  CalmStack
//
//  Performance optimization utilities
//

import SwiftUI
import Combine

// MARK: - Performance Manager
@MainActor
class PerformanceManager: ObservableObject {
    static let shared = PerformanceManager()
    
    @Published var isLowPerformanceMode: Bool = false
    
    init() {
        detectDeviceCapabilities()
    }
    
    private func detectDeviceCapabilities() {
        // Check available memory
        let memoryInfo = ProcessInfo.processInfo.physicalMemory
        let memoryGB = Double(memoryInfo) / 1_000_000_000
        
        // Enable low performance mode for older devices
        if memoryGB < 3.0 {
            isLowPerformanceMode = true
        }
    }
    
    // Optimized animation duration
    var animationDuration: Double {
        isLowPerformanceMode ? 0.2 : 0.3
    }
    
    // Optimized frame rate for game loops
    var gameLoopInterval: Double {
        isLowPerformanceMode ? 0.05 : 0.033 // 20fps vs 30fps
    }
    
    // Should enable shadows
    var enableShadows: Bool {
        !isLowPerformanceMode
    }
    
    // Should enable blur effects
    var enableBlur: Bool {
        !isLowPerformanceMode
    }
}

// MARK: - Throttled Publisher
extension Publisher {
    func throttleUI() -> Publishers.Throttle<Self, RunLoop> {
        throttle(for: .milliseconds(16), scheduler: RunLoop.main, latest: true)
    }
}

// MARK: - Optimized Animation Modifier
struct OptimizedAnimation: ViewModifier {
    let animation: Animation
    
    func body(content: Content) -> some View {
        content
            .animation(
                PerformanceManager.shared.isLowPerformanceMode 
                    ? .easeOut(duration: 0.15) 
                    : animation,
                value: UUID()
            )
    }
}

// MARK: - Conditional Shadow Modifier
struct ConditionalShadow: ViewModifier {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
    
    func body(content: Content) -> some View {
        if PerformanceManager.shared.enableShadows {
            content
                .shadow(color: color, radius: radius, x: x, y: y)
        } else {
            content
        }
    }
}

extension View {
    func optimizedShadow(color: Color = .black.opacity(0.2), radius: CGFloat = 8, x: CGFloat = 0, y: CGFloat = 4) -> some View {
        modifier(ConditionalShadow(color: color, radius: radius, x: x, y: y))
    }
}

// MARK: - Debounced State
@propertyWrapper
struct DebouncedState<Value>: DynamicProperty {
    @State private var value: Value
    @State private var debouncedValue: Value
    
    private let delay: Double
    
    init(wrappedValue: Value, delay: Double = 0.1) {
        _value = State(initialValue: wrappedValue)
        _debouncedValue = State(initialValue: wrappedValue)
        self.delay = delay
    }
    
    var wrappedValue: Value {
        get { debouncedValue }
        nonmutating set {
            value = newValue
            Task {
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                await MainActor.run {
                    debouncedValue = value
                }
            }
        }
    }
    
    var projectedValue: Binding<Value> {
        Binding(
            get: { debouncedValue },
            set: { wrappedValue = $0 }
        )
    }
}

// MARK: - Lazy View Loading
struct LazyView<Content: View>: View {
    let build: () -> Content
    
    init(_ build: @escaping () -> Content) {
        self.build = build
    }
    
    var body: Content {
        build()
    }
}

// MARK: - Memory-Efficient Image Cache
actor ImageCache {
    static let shared = ImageCache()
    
    private var cache: [String: UIImage] = [:]
    private let maxCacheSize = 50
    
    func image(for key: String) -> UIImage? {
        cache[key]
    }
    
    func setImage(_ image: UIImage, for key: String) {
        // Remove oldest if at capacity
        if cache.count >= maxCacheSize {
            cache.removeValue(forKey: cache.keys.first!)
        }
        cache[key] = image
    }
    
    func clearCache() {
        cache.removeAll()
    }
}

// MARK: - Frame Rate Limiter for Game Loops
class FrameRateLimiter {
    private var lastUpdateTime: CFTimeInterval = 0
    private let targetInterval: CFTimeInterval
    
    init(fps: Int = 60) {
        self.targetInterval = 1.0 / CFTimeInterval(fps)
    }
    
    func shouldUpdate() -> Bool {
        let currentTime = CACurrentMediaTime()
        if currentTime - lastUpdateTime >= targetInterval {
            lastUpdateTime = currentTime
            return true
        }
        return false
    }
}

// MARK: - Object Pool for Reusable Game Objects
class ObjectPool<T> {
    private var available: [T] = []
    private var inUse: [T] = []
    private let factory: () -> T
    private let reset: (T) -> Void
    
    init(initialSize: Int = 10, factory: @escaping () -> T, reset: @escaping (T) -> Void) {
        self.factory = factory
        self.reset = reset
        
        for _ in 0..<initialSize {
            available.append(factory())
        }
    }
    
    func acquire() -> T {
        if let object = available.popLast() {
            inUse.append(object)
            return object
        } else {
            let newObject = factory()
            inUse.append(newObject)
            return newObject
        }
    }
    
    func release(_ object: T) {
        if let index = inUse.firstIndex(where: { $0 as AnyObject === object as AnyObject }) {
            inUse.remove(at: index)
            reset(object)
            available.append(object)
        }
    }
    
    func releaseAll() {
        for object in inUse {
            reset(object)
            available.append(object)
        }
        inUse.removeAll()
    }
}
