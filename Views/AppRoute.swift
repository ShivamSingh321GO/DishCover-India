import Foundation

enum AppRoute: Hashable {
    case dishList(StateRegion)
    case dishDetail(Dish)
    case cooking(Dish)
}
