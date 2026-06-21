import Foundation
import Combine

@MainActor
final class AppViewModel: ObservableObject {
    @Published private(set) var states: [StateRegion] = []
    @Published private(set) var dishes: [Dish] = []
    @Published var navigationPath: [AppRoute] = []

    private let repository: IndiaCuisineRepository

    init(repository: IndiaCuisineRepository = LocalIndiaCuisineRepository()) {
        self.repository = repository
        loadContent()
    }

    func dishes(for stateID: String) -> [Dish] {
        dishes.filter { $0.stateID == stateID }
    }

    private func loadContent() {
        let content = repository.fetchContent()
        
        // Load states
        var loadedStates = content.states
        let loadedIDs = Set(loadedStates.map { $0.id })
        
        // Inject states
        for stateID in StatePathData.paths.keys {
            if !loadedIDs.contains(stateID) {
                let dummyName = nameForStateID(stateID)
                loadedStates.append(StateRegion(id: stateID, name: dummyName, mapAnchor: NormalizedPoint(x: 0, y: 0)))
            }
        }
        
        states = loadedStates
        dishes = content.dishes
    }
    
    private func nameForStateID(_ id: String) -> String {
        switch id {
        case "AP": return "Andhra Pradesh"
        case "AR": return "Arunachal Pradesh"
        case "AS": return "Assam"
        case "BR": return "Bihar"
        case "CT", "CG": return "Chhattisgarh"
        case "GA": return "Goa"
        case "GJ": return "Gujarat"
        case "HR": return "Haryana"
        case "HP": return "Himachal Pradesh"
        case "JH": return "Jharkhand"
        case "KA": return "Karnataka"
        case "KL": return "Kerala"
        case "MP": return "Madhya Pradesh"
        case "MH": return "Maharashtra"
        case "MN": return "Manipur"
        case "ML": return "Meghalaya"
        case "MZ": return "Mizoram"
        case "NL": return "Nagaland"
        case "OD", "OR": return "Odisha"
        case "PB": return "Punjab"
        case "RJ": return "Rajasthan"
        case "SK": return "Sikkim"
        case "TN": return "Tamil Nadu"
        case "TG": return "Telangana"
        case "TR": return "Tripura"
        case "UP": return "Uttar Pradesh"
        case "UK", "UT": return "Uttarakhand"
        case "WB": return "West Bengal"
        case "AN": return "Andaman & Nicobar"
        case "CH": return "Chandigarh"
        case "DN": return "Dadra & Nagar Haveli"
        case "DD": return "Daman & Diu"
        case "DL": return "Delhi"
        case "JK": return "Jammu & Kashmir"
        case "LA": return "Ladakh"
        case "LD": return "Lakshadweep"
        case "PY": return "Puducherry"
        default: return "Unknown State (\(id))"
        }
    }
}
