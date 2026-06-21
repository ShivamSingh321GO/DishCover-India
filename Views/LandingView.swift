import SwiftUI

struct LandingView: View {
    // Actions
    var onPunjabTap: (() -> Void)?
    var onWestBengalTap: (() -> Void)?
    var onGujaratTap: (() -> Void)?
    var onTamilNaduTap: (() -> Void)?
    
    // State
    @State private var isAnimating = false
    @State private var showLegend = false
    @State private var isSearchActive = false
    @AppStorage("hasSeenMapDialog") private var hasSeenMapDialog = false
    @State private var showGameSceneNote = false
    
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background
    MovingBackgroundView(size: geo.size)
                    .id("background-\(geo.size.width)") // Force re-creation when size is first determined
                    .ignoresSafeArea()
                
                // Table
    VStack {
                    Spacer()
                    Image("OnlyDishtable")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width) // Ensure full width
                        .padding(.bottom, 0) // Place as close to bottom as possible
                }
                .opacity(isAnimating ? 1 : 0)
                .scaleEffect(isAnimating ? 1 : 0.95)
                .animation(.easeOut(duration: 0.8).delay(0.2), value: isAnimating)
                
                // Map
    InteractiveIndiaMap(
                    states: viewModel.states,
                    onStateTapped: { stateID in
                        if let state = viewModel.states.first(where: { $0.id == stateID }) {
                            viewModel.navigationPath.append(.dishList(state))
                        } else if stateID == "PB" {
                             onPunjabTap?()
                        } else if stateID == "WB" {
                             onWestBengalTap?()
                        } else if stateID == "GJ" {
                             onGujaratTap?()
                        } else if stateID == "TN" {
                             onTamilNaduTap?()
                        }
                    }
                )
                .frame(width: geo.size.width * 0.85) // Adaptive width
                .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                .padding(.bottom, geo.size.height * 0.02)
                .opacity(isAnimating ? 1 : 0)
                .scaleEffect(isAnimating ? 1 : 0.92)
                .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.4), value: isAnimating)


                // UI
    VStack {
                    ZStack(alignment: .top) {
                        HStack(alignment: .top) {
                            // Mute
                            MuteButton()
                                .padding(.top, 60)
                                .padding(.leading, 30)
                            
                            Spacer()
                            
                            // Bar
                            LandingTopBar(
                                showLegend: $showLegend,
                                isSearchActive: $isSearchActive,
                                onStateFound: { stateID in
                                    if let state = viewModel.states.first(where: { $0.id == stateID }) {
                                        viewModel.navigationPath.append(.dishList(state))
                                    }
                                }
                            )
                            .padding(.top, 60)
                            .padding(.trailing, 50)
                        }
                        
                        // Legend
                        if showLegend {
                            DishLegendCard()
                                .padding(.top, 120) // Positioned below the TopBar
                                .padding(.trailing, 50)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }
                        
                        // Title
                        Text("Cook Across India")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .kerning(2)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, Color(hex: "FFF5E1") ?? .white],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 12)
                            .background {
                                ZStack {
                                    Capsule()
                                        .fill(.ultraThinMaterial)
                                        .opacity(0.8)
                                    Capsule()
                                        .stroke(
                                            LinearGradient(
                                                colors: [.white.opacity(0.6), .clear, .white.opacity(0.2)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1.5
                                        )
                                }
                                .shadow(color: .black.opacity(0.2), radius: 15, x: 0, y: 8)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 60)
                            .scaleEffect(isAnimating ? 1.0 : 0.9)
                            .opacity(isAnimating && !isSearchActive ? 1.0 : 0.0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(isSearchActive ? 0 : 0.6), value: isAnimating)
                            .animation(.easeInOut(duration: 0.3), value: isSearchActive)
                    }
                    
                    Spacer()
                }
                
                // Modal
                if showGameSceneNote {
                    ZStack {
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()
                            .onTapGesture {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    showGameSceneNote = false
                                    hasSeenMapDialog = true
                                }
                            }
                        
                        VStack(spacing: 20) {
                            Text("Map Interactivity")
                                .font(.title2.weight(.bold))
                                .foregroundColor(Color(hex: "4A3219"))
                            
                            VStack(alignment: .leading, spacing: 14) {
                                Text("Note: GameScene is only available for Punjab and West Bengal due to asset images size limitation.")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.black.opacity(0.8))
                                    .fixedSize(horizontal: false, vertical: true)
                                
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(Color(hex: "E9C46A") ?? .yellow)
                                        .stroke(Color.orange.opacity(0.8), lineWidth: 2)
                                        .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                                        .frame(width: 16, height: 16)
                                    Text("Tap on Punjab to explore its dishes and cook it.")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundColor(Color(hex: "4A3219"))
                                }
                                
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(Color(hex: "F2C4A2") ?? .pink)
                                        .stroke(Color.white, lineWidth: 2)
                                        .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                                        .frame(width: 16, height: 16)
                                    Text("Tap on West Bengal to explore its dishes and cook it.")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundColor(Color(hex: "4A3219"))
                                }
                                
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(Color.teal.opacity(0.8))
                                        .stroke(Color.white, lineWidth: 2)
                                        .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                                        .frame(width: 16, height: 16)
                                    Text("Tap on any other state to explore its dishes.")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundColor(Color(hex: "4A3219"))
                                }
                            }
                            .padding(.horizontal, 10)
                            
                            Button(action: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    showGameSceneNote = false
                                    hasSeenMapDialog = true
                                }
                            }) {
                                Text("OK")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.orange)
                                    .clipShape(Capsule())
                                    .shadow(color: .orange.opacity(0.4), radius: 5, y: 2)
                            }
                            .padding(.top, 10)
                        }
                        .padding(24)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
                        .frame(width: 320)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                    .zIndex(100)
                }
            }
            .onAppear {
                isAnimating = true
                AudioManager.shared.playLoopingTrack(named: "Home-screen-audio")
                
                // Auto-show
                if !hasSeenMapDialog {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            showGameSceneNote = true
                        }
                    }
                }
            }
            .ignoresSafeArea() // Ensure full screen coverage
        }
        .ignoresSafeArea()
    }
}

#Preview {
    LandingView()
}

struct MovingBackgroundView: View {
    let size: CGSize
    @State private var isAnimating = false
    
    var body: some View {
        ZStack(alignment: .leading) {
            HStack(spacing: 0) {
                Image("BG-cultural")
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height + 20)
                
                Image("BG-cultural")
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height + 20)
            }
            .offset(x: isAnimating ? -size.width : 0)
        }
        .frame(width: size.width, height: size.height, alignment: .leading)
        .clipped()
        .offset(y: -10)
        .overlay(
            Color.black.opacity(0.2) // Subtle dark overlay
        )
        .onAppear {
            guard size.width > 0 else { return }
            // Small async delay to ensure SwiftUI registers the state change for animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isAnimating = true
            }
        }
        .animation(.linear(duration: 30).repeatForever(autoreverses: false), value: isAnimating)
    }
}
