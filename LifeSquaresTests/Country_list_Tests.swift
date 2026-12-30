@testable import LifeSquares
internal import Foundation
import Testing
internal import LifeSquaresKit

@MainActor
struct Country_list_Tests {
    
    @Test func list_translatesNames_andSortsByName() {
        let result = Country.list(codes: ["CH", "PL"], locale: Locale(identifier: "ru"))

        #expect(result.map(\.name) == ["Польша", "Швейцария"])
    }
}
