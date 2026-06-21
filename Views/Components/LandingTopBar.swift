import SwiftUI

struct LandingTopBar: View {
    @Binding var showLegend: Bool
    @Binding var isSearchActive: Bool
    @State private var searchText = ""
    @State private var searchError: String?
    
    var onStateFound: (String) -> Void
    
    var body: some View {
        VStack(alignment: .trailing, spacing: 12) {
            HStack(spacing: 15) {
                // Search Bar Expansion
                if isSearchActive {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.white.opacity(0.7))
                        
                        TextField("", text: $searchText, prompt: 
                            Text("search an indian state to cook a dish")
                                .foregroundColor(.white.opacity(0.5))
                        )
                        .textFieldStyle(.plain)
                        .foregroundColor(.white)
                        .autocorrectionDisabled()
                        .onSubmit {
                            performSearch()
                        }
                        
                        if !searchText.isEmpty {
                            Button(action: { searchText = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.white.opacity(0.5))
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(width: 300, height: 44)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                }
                
                // Action Buttons
                HStack(spacing: 0) {
                    // Info Button
                    Button(action: {
                        withAnimation(.spring()) {
                            showLegend.toggle()
                            if showLegend { isSearchActive = false }
                        }
                    }) {
                        Image(systemName: showLegend ? "info.circle.fill" : "info.circle")
                            .font(.system(size: 22, weight: .semibold))
                            .frame(width: 50, height: 50)
                            .background(showLegend ? Color.white.opacity(0.2) : Color.clear)
                    }
                    
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 1, height: 24)
                    
                    // Search Toggle Button
                    Button(action: {
                        withAnimation(.spring()) {
                            isSearchActive.toggle()
                            if isSearchActive { showLegend = false }
                            if !isSearchActive { searchError = nil }
                        }
                    }) {
                        Image(systemName: isSearchActive ? "magnifyingglass.circle.fill" : "magnifyingglass")
                            .font(.system(size: 22, weight: .semibold))
                            .frame(width: 50, height: 50)
                            .background(isSearchActive ? Color.white.opacity(0.2) : Color.clear)
                    }
                }
                .buttonStyle(.plain)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
                )
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.15), radius: 10, y: 5)
            }
            
            // Search Error Message
            if let error = searchError {
                Text(error)
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.red.opacity(0.8))
                    .clipShape(Capsule())
                    .padding(.top, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            
            // Legend is handled externally by LandingView using showLegend binding
        }
    }
    
    private func performSearch() {
        let normalizedSearch = searchText.lowercased().trimmingCharacters(in: .whitespaces)
        
        let validStates = ["punjab": "PB", "westbengal": "WB", "west bengal": "WB", "gujrat": "GJ", "gujarat": "GJ", "tamilnadu": "TN", "tamil nadu": "TN"]
        
        if let stateID = validStates[normalizedSearch] {
            searchError = nil
            isSearchActive = false
            searchText = ""
            onStateFound(stateID)
        } else {
            withAnimation(.shake) {
                searchError = "this state is not implemented yet."
            }
            // Auto-hide error after 3 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation {
                    if searchError == "this state is not implemented yet." {
                        searchError = nil
                    }
                }
            }
        }
    }
}

struct TopBarButtonIcon: View {
    let systemName: String
    let isActive: Bool
    
    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 20, weight: isActive ? .bold : .medium))
            .foregroundColor(isActive ? .white : .white.opacity(0.8))
            .frame(width: 50, height: 44)
            .background(isActive ? Color.white.opacity(0.2) : Color.clear)
    }
}

extension Animation {
    static var shake: Animation {
        Animation.interactiveSpring(response: 0.15, dampingFraction: 0.2, blendDuration: 0.2)
    }
}
