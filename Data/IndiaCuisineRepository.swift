import Foundation

protocol IndiaCuisineRepository {
    func fetchContent() -> AppContent
}

struct LocalIndiaCuisineRepository: IndiaCuisineRepository {
    func fetchContent() -> AppContent {
        guard let url = Bundle.main.url(forResource: "india_cuisine", withExtension: "json") else {
            return AppContent(states: [], dishes: [])
        }

        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(AppContent.self, from: data)
        } catch {
            print("Error decoding data: \(error)")
            return AppContent(states: [], dishes: [])
        }
    }
}
