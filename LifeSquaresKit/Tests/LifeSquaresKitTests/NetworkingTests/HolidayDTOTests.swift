import Testing
internal import Foundation
@testable internal import LifeSquaresKit

struct HolidayDTOTests {

    @Test func normalHoliday_transformsCorrectly() {
        let dto = HolidayDTO(date: "2026-10-15", name: "SomeHoliday", nationalHoliday: true, holidayTypes: ["Public"])
        let holiday = dto.toHoliday()

        #expect(holiday?.day == Day(year: 2026, month: 10, date: 15))
        #expect(holiday?.name == "SomeHoliday")
    }

    @Test func corruptedDate_returnsNil() {
        let dto = HolidayDTO(date: "123345567", name: "SomeHoliday", nationalHoliday: true, holidayTypes: ["Public"])
        let holiday = dto.toHoliday()

        #expect(holiday == nil)
    }

    @Test(arguments: [
        (true, ["School"]),
        (false, ["Public"])
    ])
    func isNational_and_nonGlobal_check_worksCorrectly(global: Bool, types: [String]) {
        let dto = HolidayDTO(date: "2026-10-15", name: "SomeHoliday", nationalHoliday: global, holidayTypes: types)

        #expect(dto.isNationalPublic == false)
    }

}
