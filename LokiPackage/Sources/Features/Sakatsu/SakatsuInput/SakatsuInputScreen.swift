import SwiftUI
import os
import LogCore
import UICore
#if DEBUG
import SakatsuData
#endif

// MARK: Actions

enum SakatsuInputScreenAction {
    case onErrorAlertDismiss
    case onCancelButtonClick
}

enum SakatsuInputScreenAsyncAction {
    case task
    case onSaveButtonClick
}

// MARK: - View

struct SakatsuInputScreen: View {
    @StateObject private var viewModel: SakatsuInputViewModel

    var body: some View {
        SakatsuInputView(
            sakatsu: viewModel.uiState.sakatsu,
            send: { action in
                viewModel.send(.view(action))
            },
        )
        .navigationTitle(String(localized: "Register Sakatsu", bundle: .module))
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            toolbarContent(
                saveButtonDisabled: viewModel.uiState.sakatsu.facilityName.isEmpty,
                onSaveButtonClick: {
                    Task {
                        await viewModel.sendAsync(.screen(.onSaveButtonClick))
                    }
                },
                onCancelButtonClick: { viewModel.send(.screen(.onCancelButtonClick)) },
            )
        }
        .errorAlert(
            error: viewModel.uiState.sakatsuInputError,
            onDismiss: { viewModel.send(.screen(.onErrorAlertDismiss)) },
        )
        .task {
            await viewModel.sendAsync(.screen(.task))
        }
    }

    init(
        sakatsuEditMode: SakatsuEditMode,
        onSakatsuSave: @escaping () -> Void,
        onCancelButtonClick: @escaping () -> Void,
    ) {
        Logger.standard.debug("\(#function, privacy: .public)")

        self._viewModel = StateObject(wrappedValue: SakatsuInputViewModel(
            sakatsuEditMode: sakatsuEditMode,
            onSakatsuSave: onSakatsuSave,
            onCancelButtonClick: onCancelButtonClick,
        ))
    }
}

// MARK: - Privates

private extension SakatsuInputScreen {
    @ToolbarContentBuilder
    func toolbarContent(
        saveButtonDisabled: Bool,
        onSaveButtonClick: @escaping () -> Void,
        onCancelButtonClick: @escaping () -> Void,
    ) -> some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .confirm, action: onSaveButtonClick)
                    .accessibilityLabel(String(localized: "Save", bundle: .module))
                    .disabled(saveButtonDisabled)
            }

            ToolbarItem(placement: .topBarLeading) {
                Button(role: .cancel, action: onCancelButtonClick) {
                    Image(systemName: "xmark")
                }
                .accessibilityLabel(String(localized: "Cancel", bundle: .module))
            }
        } else {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onSaveButtonClick) {
                    Text("Save", bundle: .module)
                        .bold()
                }
                .disabled(saveButtonDisabled)
            }

            ToolbarItem(placement: .topBarLeading) {
                Button(String(localized: "Cancel", bundle: .module), role: .cancel, action: onCancelButtonClick)
            }
        }
    }
}

#if DEBUG
// MARK: - Previews

#Preview {
    NavigationStack {
        SakatsuInputScreen(
            sakatsuEditMode: .edit(sakatsu: .preview),
            onSakatsuSave: {},
            onCancelButtonClick: {},
        )
    }
}
#endif
