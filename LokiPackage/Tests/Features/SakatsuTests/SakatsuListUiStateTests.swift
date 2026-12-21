import Foundation
import Testing
import SakatsuData
@testable import SakatsuFeature

struct SakatsuListUiStateTests {
    @Test
    func removesSelectedSearchResultsAndKeepsHiddenRecords() {
        let records = ["サウナA", "温泉B", "サウナC", "サウナD"].map { name in
            var sakatsu = Sakatsu()
            sakatsu.facilityName = name
            return sakatsu
        }
        var state = SakatsuListUiState(sakatsus: records, searchText: "サウナ")

        state.removeSakatsus(at: IndexSet([0, 1]))

        #expect(state.sakatsus == [records[1], records[3]])
        #expect(state.filteredSakatsus == [records[3]])
    }

    @Test
    func removesFirstAndLastRecordsTogether() {
        let records = [Sakatsu(), Sakatsu(), Sakatsu()]
        var state = SakatsuListUiState(sakatsus: records)

        state.removeSakatsus(at: IndexSet([0, 2]))

        #expect(state.sakatsus == [records[1]])
    }
}
