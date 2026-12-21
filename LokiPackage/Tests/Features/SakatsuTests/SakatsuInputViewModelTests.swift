import Testing
import SakatsuData
@testable import SakatsuFeature

@MainActor
struct SakatsuInputViewModelTests {
    @Test(arguments: [SaveFailure.read, .write])
    func failedSaveKeepsInputAndDoesNotNotifyParent(_ failure: SaveFailure) async {
        let existing = Sakatsu()
        let repository = Repository(sakatsus: [existing], failure: failure)
        var didSave = false
        let viewModel = SakatsuInputViewModel(
            sakatsuEditMode: .new,
            onSakatsuSave: { didSave = true },
            onCancelButtonClick: {},
            sakatsuRepository: repository,
        )
        await viewModel.sendAsync(.screen(.task))
        viewModel.send(.view(.onFacilityNameChange("サウナ")))

        await viewModel.sendAsync(.screen(.onSaveButtonClick))

        #expect(await repository.writeCount == (failure == .read ? 0 : 1))
        #expect(await repository.records == [existing])
        #expect(!didSave)
        #expect(viewModel.uiState.sakatsuInputError == .sakatsuSaveFailed)
        #expect(viewModel.uiState.sakatsu.facilityName == "サウナ")
    }

    @Test
    func editingUpdatesExistingRecordAndNotifiesParent() async {
        let existing = Sakatsu()
        let repository = Repository(sakatsus: [existing])
        var didSave = false
        let viewModel = SakatsuInputViewModel(
            sakatsuEditMode: .edit(sakatsu: existing),
            onSakatsuSave: { didSave = true },
            onCancelButtonClick: {},
            sakatsuRepository: repository,
        )
        await viewModel.sendAsync(.screen(.task))
        viewModel.send(.view(.onFacilityNameChange("更新後")))

        await viewModel.sendAsync(.screen(.onSaveButtonClick))

        let records = await repository.records
        #expect(records.map(\.id) == [existing.id])
        #expect(records.first?.facilityName == "更新後")
        #expect(didSave)
        #expect(viewModel.uiState.sakatsuInputError == nil)
    }

    enum SaveFailure: Error {
        case read
        case write
    }

    private actor Repository: SakatsuRepository {
        private(set) var records: [Sakatsu]
        private(set) var writeCount = 0
        private let failure: SaveFailure?

        init(sakatsus: [Sakatsu], failure: SaveFailure? = nil) {
            self.records = sakatsus
            self.failure = failure
        }

        func sakatsus() throws -> [Sakatsu] {
            if failure == .read { throw SaveFailure.read }
            return records
        }

        func saveSakatsus(_ sakatsus: [Sakatsu]) throws {
            writeCount += 1
            if failure == .write { throw SaveFailure.write }
            records = sakatsus
        }

        func makeDefaultSaunaSet() -> SaunaSet {
            .init()
        }
    }
}
