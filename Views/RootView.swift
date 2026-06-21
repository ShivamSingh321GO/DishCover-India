import SwiftUI

struct RootView: View {
    @EnvironmentObject var viewModel: AppViewModel

    var body: some View {
        ZStack {
            if viewModel.navigationPath.isEmpty {
                landingViewComponent
                    .transition(.opacity)
            } else {
                NavigationStack(path: Binding(
                    get: { Array(viewModel.navigationPath.dropFirst()) },
                    set: { newValue in
                        if let first = viewModel.navigationPath.first {
                            viewModel.navigationPath = [first] + newValue
                        }
                    }
                )) {
                    Group {
                        if let firstRoute = viewModel.navigationPath.first {
                            switch firstRoute {
                            case .dishList(let state):
                                DishListView(state: state)
                            case .dishDetail(let dish):
                                DishDetailView(dish: dish)
                            case .cooking(let dish):
                                CookingView(dish: dish, onBackToMap: {
                                    withAnimation {
                                        viewModel.navigationPath.removeAll()
                                    }
                                })
                            }
                        }
                    }
                    .navigationDestination(for: AppRoute.self) { route in
                        switch route {
                        case .dishList(let state):
                            DishListView(state: state)
                        case .dishDetail(let dish):
                            DishDetailView(dish: dish)
                        case .cooking(let dish):
                            CookingView(dish: dish, onBackToMap: {
                                withAnimation {
                                    viewModel.navigationPath.removeAll()
                                }
                            })
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.6), value: viewModel.navigationPath.isEmpty)
    }
    
    private var landingViewComponent: some View {
        LandingView(
            onPunjabTap: {
                if let state = viewModel.states.first(where: { $0.id == "PB" }) {
                    viewModel.navigationPath.append(.dishList(state))
                }
            },
            onWestBengalTap: {
                if let state = viewModel.states.first(where: { $0.id == "WB" }) {
                    viewModel.navigationPath.append(.dishList(state))
                }
            },
            onGujaratTap: {
                if let state = viewModel.states.first(where: { $0.id == "GJ" }) {
                    viewModel.navigationPath.append(.dishList(state))
                }
            },
            onTamilNaduTap: {
                if let state = viewModel.states.first(where: { $0.id == "TN" }) {
                    viewModel.navigationPath.append(.dishList(state))
                }
            }
        )
    }
}

#Preview {
    RootView()
        .environmentObject(AppViewModel())
}
