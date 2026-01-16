//
//  BlockPuzzleGameView.swift
//  CalmStack
//
//  Block Puzzle - Simple, working version
//

import SwiftUI

// MARK: - Block Types
enum PuzzleBlockType: CaseIterable {
    case I, O, T, S, Z, J, L
    
    var shape: [[Int]] {
        switch self {
        case .I: return [[1,1,1,1]]
        case .O: return [[1,1],[1,1]]
        case .T: return [[0,1,0],[1,1,1]]
        case .S: return [[0,1,1],[1,1,0]]
        case .Z: return [[1,1,0],[0,1,1]]
        case .J: return [[1,0,0],[1,1,1]]
        case .L: return [[0,0,1],[1,1,1]]
        }
    }
    
    var color: Color {
        switch self {
        case .I: return Color(red: 0.2, green: 0.85, blue: 0.95)
        case .O: return Color(red: 1.0, green: 0.9, blue: 0.3)
        case .T: return Color(red: 0.8, green: 0.4, blue: 0.8)
        case .S: return Color(red: 0.4, green: 0.9, blue: 0.45)
        case .Z: return Color(red: 1.0, green: 0.4, blue: 0.4)
        case .J: return Color(red: 0.4, green: 0.5, blue: 0.95)
        case .L: return Color(red: 1.0, green: 0.6, blue: 0.3)
        }
    }
}

// MARK: - Piece
struct FallingPiece {
    var type: PuzzleBlockType
    var shape: [[Int]]
    var x: Int
    var y: Int
    
    init(type: PuzzleBlockType) {
        self.type = type
        self.shape = type.shape
        self.x = 4 - shape[0].count / 2
        self.y = 0
    }
    
    mutating func rotate() {
        let r = shape.count, c = shape[0].count
        var new = Array(repeating: Array(repeating: 0, count: r), count: c)
        for i in 0..<r {
            for j in 0..<c {
                new[j][r-1-i] = shape[i][j]
            }
        }
        shape = new
    }
}

// MARK: - Game View
struct BlockPuzzleGameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var adManager: AdManager
    
    @State private var state: SimpleGameState = .ready
    @State private var grid: [[Color?]]
    @State private var piece: FallingPiece?
    @State private var nextPiece: FallingPiece?
    @State private var holdPiece: FallingPiece?
    @State private var canHold = true
    @State private var score = 0
    @State private var level = 1
    @State private var lines = 0
    @State private var timer: Task<Void, Never>?
    @State private var dragStart: Int = 4
    
    let W = 10, H = 20
    
    init() {
        _grid = State(initialValue: Array(repeating: Array(repeating: nil, count: 10), count: 20))
    }
    
    var body: some View {
        GeometryReader { g in
            let cell = min((g.size.height - 140) / CGFloat(H), (g.size.width - 80) / CGFloat(W))
            let bW = cell * CGFloat(W), bH = cell * CGFloat(H)
            
            ZStack {
                // Background
                LinearGradient(colors: [Color(hex: "1a1625"), Color(hex: "2d1f3d")], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    header.frame(height: 80)
                    
                    if state == .ready {
                        startView
                    } else if state == .playing {
                        gameView(cell: cell, bW: bW, bH: bH, sW: g.size.width)
                    } else {
                        endView
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    var header: some View {
        HStack {
            Button { timer?.cancel(); dismiss() } label: {
                Image(systemName: "xmark").font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white).frame(width: 32, height: 32)
                    .background(Color.white.opacity(0.1)).clipShape(Circle())
            }
            Spacer()
            HStack(spacing: 20) {
                stat("\(score)", "SCORE")
                stat("\(level)", "LEVEL")
                stat("\(lines)", "LINES")
            }
            Spacer()
            Color.clear.frame(width: 32)
        }.padding(.horizontal)
    }
    
    func stat(_ v: String, _ l: String) -> some View {
        VStack(spacing: 2) {
            Text(v).font(.system(size: 16, weight: .bold, design: .monospaced)).foregroundColor(.white)
            Text(l).font(.system(size: 8, weight: .bold)).foregroundColor(.gray)
        }
    }
    
    var startView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "square.stack.3d.up.fill").font(.system(size: 50)).foregroundColor(.purple)
            Text(L10n.shared.blockPuzzle).font(.system(size: 26, weight: .bold)).foregroundColor(.white)
            Button("Start") { start() }
                .font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                .frame(width: 140, height: 44).background(Color.purple).cornerRadius(22)
            Spacer()
        }
    }
    
    func gameView(cell: CGFloat, bW: CGFloat, bH: CGFloat, sW: CGFloat) -> some View {
        HStack(spacing: 0) {
            // Hold
            VStack {
                Text(L10n.shared.holdPuzzle).font(.system(size: 8, weight: .bold)).foregroundColor(.gray)
                ZStack {
                    RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.05)).frame(width: 40, height: 36)
                    if let h = holdPiece { miniView(h, 7) }
                }
                Spacer()
            }.frame(width: (sW - bW) / 2).padding(.top, 8)
            
            // Board
            ZStack {
                RoundedRectangle(cornerRadius: 4).stroke(Color.purple.opacity(0.5), lineWidth: 2)
                
                // Grid
                VStack(spacing: 0) {
                    ForEach(0..<H, id: \.self) { r in
                        HStack(spacing: 0) {
                            ForEach(0..<W, id: \.self) { c in
                                ZStack {
                                    Rectangle().stroke(Color.white.opacity(0.08), lineWidth: 0.5)
                                    if let col = grid[r][c] {
                                        Rectangle().fill(col).padding(1)
                                    }
                                }.frame(width: cell, height: cell)
                            }
                        }
                    }
                }
                
                // Piece
                if let p = piece {
                    pieceView(p, cell, bW, bH)
                    ghostView(p, cell, bW, bH)
                }
            }
            .frame(width: bW, height: bH)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 8)
                .onChanged { drag(v: $0, cell: cell) }
                .onEnded { dragEnd(v: $0) })
            .onTapGesture { rotatePiece() }
            
            // Next
            VStack {
                Text(L10n.shared.nextPuzzle).font(.system(size: 8, weight: .bold)).foregroundColor(.gray)
                ZStack {
                    RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.05)).frame(width: 40, height: 36)
                    if let n = nextPiece { miniView(n, 7) }
                }
                Spacer()
            }.frame(width: (sW - bW) / 2).padding(.top, 8)
        }
    }
    
    func pieceView(_ p: FallingPiece, _ cell: CGFloat, _ bW: CGFloat, _ bH: CGFloat) -> some View {
        ForEach(0..<p.shape.count, id: \.self) { r in
            ForEach(0..<p.shape[r].count, id: \.self) { c in
                if p.shape[r][c] == 1 {
                    RoundedRectangle(cornerRadius: 2).fill(p.type.color)
                        .frame(width: cell - 2, height: cell - 2)
                        .position(x: CGFloat(p.x + c) * cell + cell/2, y: CGFloat(p.y + r) * cell + cell/2)
                }
            }
        }.frame(width: bW, height: bH)
    }
    
    func ghostView(_ p: FallingPiece, _ cell: CGFloat, _ bW: CGFloat, _ bH: CGFloat) -> some View {
        var g = p
        while valid(g, dx: 0, dy: 1) { g.y += 1 }
        return Group {
            if g.y > p.y {
                ForEach(0..<g.shape.count, id: \.self) { r in
                    ForEach(0..<g.shape[r].count, id: \.self) { c in
                        if g.shape[r][c] == 1 {
                            RoundedRectangle(cornerRadius: 2).stroke(p.type.color.opacity(0.3), lineWidth: 1)
                                .frame(width: cell - 2, height: cell - 2)
                                .position(x: CGFloat(g.x + c) * cell + cell/2, y: CGFloat(g.y + r) * cell + cell/2)
                        }
                    }
                }.frame(width: bW, height: bH)
            }
        }
    }
    
    func miniView(_ p: FallingPiece, _ s: CGFloat) -> some View {
        VStack(spacing: 1) {
            ForEach(0..<p.shape.count, id: \.self) { r in
                HStack(spacing: 1) {
                    ForEach(0..<p.shape[r].count, id: \.self) { c in
                        if p.shape[r][c] == 1 {
                            Rectangle().fill(p.type.color).frame(width: s, height: s)
                        } else {
                            Color.clear.frame(width: s, height: s)
                        }
                    }
                }
            }
        }
    }
    
    var endView: some View {
        VStack(spacing: 16) {
            Spacer()
            Text(L10n.shared.gameOver).font(.system(size: 24, weight: .bold)).foregroundColor(.white)
            Text("\(score)").font(.system(size: 36, weight: .bold, design: .monospaced)).foregroundColor(.white)
            Text(L10n.shared.levelAndLines(level, lines)).font(.system(size: 13)).foregroundColor(.gray)
            
            Button { watchAd() } label: {
                Label("Continue", systemImage: "play.fill")
            }.font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                .frame(width: 180, height: 44).background(Color.orange).cornerRadius(22)
            
            Button("Play Again") { start() }
                .font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                .frame(width: 180, height: 44).background(Color.purple).cornerRadius(22)
            
            Button("Done") { save() }.font(.system(size: 12)).foregroundColor(.gray)
            Spacer()
        }
    }
    
    // MARK: - Logic
    func start() {
        grid = Array(repeating: Array(repeating: nil, count: W), count: H)
        score = 0; level = 1; lines = 0; canHold = true; holdPiece = nil
        state = .playing
        nextPiece = FallingPiece(type: PuzzleBlockType.allCases.randomElement()!)
        spawn()
        loop()
    }
    
    func loop() {
        timer?.cancel()
        timer = Task(priority: .userInitiated) {
            while state == .playing && !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(max(0.1, 0.7 - Double(level-1)*0.05) * 1_000_000_000))
                await MainActor.run { if state == .playing { down() } }
            }
        }
    }
    
    func spawn() {
        piece = nextPiece
        nextPiece = FallingPiece(type: PuzzleBlockType.allCases.randomElement()!)
        canHold = true
        if let p = piece {
            dragStart = p.x
            if !valid(p, dx: 0, dy: 0) {
                state = .finished
                timer?.cancel()
                SoundManager.shared.onGameOver()
            }
        }
    }
    
    func valid(_ p: FallingPiece, dx: Int, dy: Int, shape: [[Int]]? = nil) -> Bool {
        let s = shape ?? p.shape
        for r in 0..<s.count {
            for c in 0..<s[r].count {
                if s[r][c] == 1 {
                    let x = p.x + dx + c, y = p.y + dy + r
                    if x < 0 || x >= W || y >= H { return false }
                    if y >= 0 && grid[y][x] != nil { return false }
                }
            }
        }
        return true
    }
    
    func down() {
        guard var p = piece else { return }
        if valid(p, dx: 0, dy: 1) { p.y += 1; piece = p }
        else { lock() }
    }
    
    func drop() {
        guard var p = piece else { return }
        var d = 0
        while valid(p, dx: 0, dy: 1) { p.y += 1; d += 1 }
        score += d * 2
        piece = p
        SoundManager.shared.playWithHaptic(.pieceLock, haptic: .heavy)
        lock()
    }
    
    func rotatePiece() {
        guard var p = piece else { return }
        var r = p; r.rotate()
        for k in [0, -1, 1, -2, 2] {
            if valid(p, dx: k, dy: 0, shape: r.shape) {
                p.x += k; p.shape = r.shape; piece = p; dragStart = p.x
                SoundManager.shared.playWithHaptic(.pieceRotate, haptic: .light)
                return
            }
        }
    }
    
    func hold() {
        guard canHold, let cur = piece else { return }
        if var h = holdPiece {
            h.x = 4 - h.shape[0].count/2; h.y = 0; h.shape = h.type.shape
            holdPiece = FallingPiece(type: cur.type)
            piece = h; dragStart = h.x
        } else {
            holdPiece = FallingPiece(type: cur.type)
            spawn()
        }
        canHold = false
    }
    
    func lock() {
        guard let p = piece else { return }
        for r in 0..<p.shape.count {
            for c in 0..<p.shape[r].count {
                if p.shape[r][c] == 1 {
                    let y = p.y + r, x = p.x + c
                    if y >= 0 && y < H && x >= 0 && x < W {
                        grid[y][x] = p.type.color
                    }
                }
            }
        }
        piece = nil
        SoundManager.shared.playWithHaptic(.pieceLock, haptic: .medium)
        clear()
    }
    
    func clear() {
        // Find full rows
        var full: [Int] = []
        for r in 0..<H {
            if grid[r].allSatisfy({ $0 != nil }) { full.append(r) }
        }
        
        // Remove immediately
        if !full.isEmpty {
            for r in full.sorted().reversed() {
                grid.remove(at: r)
                grid.insert(Array(repeating: nil, count: W), at: 0)
            }
            let pts = [0, 100, 300, 500, 800]
            score += pts[min(full.count, 4)] * level
            lines += full.count
            let oldLevel = level
            level = lines / 10 + 1
            
            SoundManager.shared.playWithHaptic(.lineClear, haptic: .success)
            if level > oldLevel {
                SoundManager.shared.onLevelUp()
            }
        }
        
        spawn()
    }
    
    func drag(v: DragGesture.Value, cell: CGFloat) {
        guard var p = piece else { return }
        let off = Int(round(v.translation.width / cell))
        let newX = dragStart + off
        if newX != p.x && valid(p, dx: newX - p.x, dy: 0) {
            p.x = newX; piece = p
        }
    }
    
    func dragEnd(v: DragGesture.Value) {
        if v.translation.height > 40 { drop() }
        else if v.translation.height < -40 { hold() }
        if let p = piece { dragStart = p.x }
    }
    
    func watchAd() {
        // Check if ad is ready
        guard adManager.isAdReady else {
            // If ad not ready, just clear top rows and continue anyway (free retry)
            for r in 0..<min(4, H) { for c in 0..<W { grid[r][c] = nil } }
            state = .playing
            spawn()
            loop()
            return
        }
        
        adManager.showRewardedAd { ok, _ in
            if ok {
                for r in 0..<min(4, self.H) { for c in 0..<self.W { self.grid[r][c] = nil } }
                self.state = .playing
                self.spawn()
                self.loop()
            }
        }
    }
    
    func save() {
        appState.saveSession(SessionResult(mode: .game, exerciseType: "Block Puzzle", score: score, duration: lines * 5))
        dismiss()
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        let r, g, b: UInt64
        switch h.count {
        case 6: (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default: (r, g, b) = (0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255)
    }
}
