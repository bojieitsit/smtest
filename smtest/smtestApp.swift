import SwiftUI

@main
struct smtestApp: App {
    @StateObject private var store = NewsStateStore()

    var body: some Scene {
        WindowGroup {
            NewsListView(
                viewModel: NewsListViewModel(
                    newsService: AppEnvironment.makeNewsService(),
                    navigationService: AppEnvironment.makeNavigationService(),
                    store: store
                )
            )
        }
    }
}
