import SwiftUI
import AppKit
import Combine

// MARK: - Model
struct AppItem: Identifiable {
    let id: Int32
    let name: String
    let icon: NSImage
    let app: NSRunningApplication
    var memoryMB: Double = 0.0
    var isSelected: Bool = false
    
    var memoryUsage: String {
        if memoryMB <= 0 { return "" }
        return memoryMB > 1024 ? String(format: "%.1fG", memoryMB / 1024) : String(format: "%.0fM", memoryMB)
    }
}

// MARK: - ViewModel/State
@MainActor
class AppListViewModel: ObservableObject {
    @Published var runningApps: [AppItem] = []
    
    func updateApps() {
        print("🔄 [Killapps] Updating app list...")
        let workspace = NSWorkspace.shared
        let apps = workspace.runningApplications
            .filter { $0.activationPolicy == .regular && $0 != NSRunningApplication.current }
        
        let allMemoryData = fetchAllMemoryUsage()
        
        let newApps = apps.map { app -> AppItem in
            let pid = app.processIdentifier
            let isSelected = self.runningApps.first(where: { $0.id == pid })?.isSelected ?? false
            return AppItem(
                id: pid,
                name: app.localizedName ?? "Unknown",
                icon: app.icon ?? NSImage(),
                app: app,
                memoryMB: allMemoryData[pid] ?? 0.0,
                isSelected: isSelected
            )
        }.sorted { 
            // 1순위: 메모리 높은 순, 2순위: 이름 알파벳 순
            if $0.memoryMB != $1.memoryMB {
                return $0.memoryMB > $1.memoryMB
            }
            return $0.name.localizedLowercase < $1.name.localizedLowercase
        }
        
        self.runningApps = newApps
    }

    private func fetchAllMemoryUsage() -> [Int32: Double] {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/ps")
        task.arguments = ["-ax", "-o", "pid=,rss="]
        
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = pipe
        
        do {
            try task.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            task.waitUntilExit()
            
            let output = String(data: data, encoding: .utf8) ?? ""
            
            if output.isEmpty {
                print("⚠️ [Killapps] 'ps' command returned empty output. Check Sandbox/Permissions.")
                return [:]
            }
            
            var dict: [Int32: Double] = [:]
            let lines = output.components(separatedBy: .newlines)
            
            for line in lines {
                let parts = line.trimmingCharacters(in: .whitespaces)
                    .components(separatedBy: .whitespaces)
                    .filter { !$0.isEmpty }
                
                if parts.count >= 2, let pid = Int32(parts[0]), let rssKB = Double(parts[1]) {
                    dict[pid] = rssKB / 1024.0
                }
            }
            
            print("✅ [Killapps] Successfully fetched memory for \(dict.count) processes.")
            return dict
        } catch {
            print("❌ [Killapps] Error running 'ps': \(error)")
            return [:]
        }
    }
    
    func killSelected() {
        let selected = runningApps.filter { $0.isSelected }
        guard !selected.isEmpty else { return }
        
        withAnimation(.easeOut(duration: 0.2)) {
            runningApps.removeAll { $0.isSelected }
        }
        
        for item in selected {
            item.app.forceTerminate()
        }
        
        Task {
            try? await Task.sleep(nanoseconds: 800_000_000)
            updateApps()
        }
    }
}

// MARK: - View
struct ContentView: View {
    @StateObject private var viewModel = AppListViewModel()
    let timer = Timer.publish(every: 5, on: .main, in: .common).autoconnect()
    
    // Drag-to-select 상태 관리
    @State private var dragStartSelectionState: Bool? = nil
    @State private var dragStartIndex: Int? = nil
    @State private var initialSelectionSnapshot: [Int32: Bool] = [:]
    let rowHeight: CGFloat = 36
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Killapps")
                        .font(.system(size: 16, weight: .bold))
                    Text("실시간 메모리 점유율 감시")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.blue)
                }
                Spacer()
                
                // 앱 새로고침 버튼
                Button(action: { viewModel.updateApps() }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 14, weight: .semibold))
                }
                .buttonStyle(.plain)
                
                // 앱 종료 버튼
                Button(action: { NSApplication.shared.terminate(nil) }) {
                    Image(systemName: "power")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.red)
                }
                .buttonStyle(.plain)
                .padding(.leading, 8)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(VisualEffectView(material: .headerView, blendingMode: .withinWindow))

            // App List (커스텀 드래그 선택을 위해 ScrollView + LazyVStack 사용)
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(viewModel.runningApps.indices, id: \.self) { index in
                        let item = viewModel.runningApps[index]
                        
                        VStack(spacing: 0) {
                            HStack(spacing: 8) {
                                Image(nsImage: item.icon)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 22, height: 22)
                                
                                Text(item.name)
                                    .font(.system(size: 13, weight: .medium))
                                    .lineLimit(1)
                                
                                // 메모리 점유율 태그 (파란색)
                                if !item.memoryUsage.isEmpty {
                                    Text(item.memoryUsage)
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 1)
                                        .background(Color.blue)
                                        .cornerRadius(4)
                                }
                                
                                Spacer()
                                
                                // 기존 Toggle 대신 아이콘으로 표현 (제스처가 상태를 바꿈)
                                Image(systemName: item.isSelected ? "checkmark.square.fill" : "square")
                                    .foregroundColor(item.isSelected ? .blue : .gray)
                                    .font(.system(size: 16))
                            }
                            .padding(.horizontal, 16)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            
                            Divider().padding(.leading, 46)
                        }
                        .frame(height: rowHeight)
                        .contentShape(Rectangle()) // 빈 공간 클릭도 인식
                        .background(index % 2 == 0 ? Color.gray.opacity(0.03) : Color.clear)
                    }
                }
                .coordinateSpace(name: "ListSpace")
                .gesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .named("ListSpace"))
                        .onChanged { value in
                            let y = value.location.y
                            let currentIndex = Int(y / rowHeight)
                            
                            // 처음 클릭/드래그 시작 시 초기 상태 저장 및 타겟 상태 설정
                            if dragStartSelectionState == nil {
                                // 현재 모든 앱의 선택 상태를 스냅샷으로 저장
                                initialSelectionSnapshot = Dictionary(uniqueKeysWithValues: viewModel.runningApps.map { ($0.id, $0.isSelected) })
                                
                                let startY = value.startLocation.y
                                let startIndex = Int(startY / rowHeight)
                                dragStartIndex = startIndex
                                
                                if startIndex >= 0 && startIndex < viewModel.runningApps.count {
                                    dragStartSelectionState = !viewModel.runningApps[startIndex].isSelected
                                } else {
                                    dragStartSelectionState = true
                                }
                            }
                            
                            // 드래그 범위(처음 클릭 지점 ~ 현재 마우스 위치)에만 타겟 상태 적용하고,
                            // 범위를 벗어난 곳은 스냅샷(원래 상태)으로 복구
                            if let targetState = dragStartSelectionState,
                               let startIdx = dragStartIndex {
                                
                                let minIdx = max(0, min(startIdx, currentIndex))
                                let maxIdx = min(viewModel.runningApps.count - 1, max(startIdx, currentIndex))
                                let dragRange = minIdx...maxIdx
                                
                                for i in 0..<viewModel.runningApps.count {
                                    if dragRange.contains(i) {
                                        viewModel.runningApps[i].isSelected = targetState
                                    } else {
                                        let pid = viewModel.runningApps[i].id
                                        if let originalState = initialSelectionSnapshot[pid] {
                                            viewModel.runningApps[i].isSelected = originalState
                                        }
                                    }
                                }
                            }
                        }
                        .onEnded { _ in
                            dragStartSelectionState = nil
                            dragStartIndex = nil
                            initialSelectionSnapshot.removeAll()
                        }
                )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            Divider()

            // Footer / Action Button
            Button(action: { viewModel.killSelected() }) {
                let count = viewModel.runningApps.filter { $0.isSelected }.count
                Text(count > 0 ? "선택한 앱 종료 (\(count))" : "종료할 앱을 선택하세요")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .disabled(viewModel.runningApps.filter { $0.isSelected }.isEmpty)
            .padding(16)
        }
        .frame(width: 320, height: 480)
        .onAppear { viewModel.updateApps() }
        .onReceive(timer) { _ in viewModel.updateApps() }
    }
}

// Helper for native macOS blurred background look
struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
