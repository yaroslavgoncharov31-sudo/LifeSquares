@testable import LifeSquares
internal import Foundation
import Testing
internal import LifeSquaresKit

struct Country_list_Tests {

    @Test func differentLocale_returnsCountriesWithTranslatedNames() async {
        let poland = Country(code: "PL", name: "Poland")
        let switzerland = Country(code: "CH", name: "Switzerland")
        let locale = Locale(identifier: "ru")

        let result = await Country.list(codes: [poland.code, switzerland.code], locale: locale)

        @MainActor #expect(result == [Country(code: "PL", name: "Польша"), Country(code: "CH", name: "Швейцария")])
    }

}
