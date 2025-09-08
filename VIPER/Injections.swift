import Factory
import UIKit

extension Container {
    var application: Factory<UIApplication> {
        self { UIApplication.shared }
    }

    private var appDelegate: AppDelegate? {
        application.callAsFunction().delegate as? AppDelegate
    }

    var appWindow: Factory<WindowProtocol?> {
        self { self.appDelegate?.window }
    }

    // MARK: Utilities
    
    var userStorage: Factory<UserStorage> {
        self { UserStorageImpl() }.singleton
    }

    var secureStorage: Factory<SecureStorage> {
        self { SecureStorageImpl(userStorage: self.userStorage.resolve()) }.singleton
    }
    
    var configs: Factory<Configs> {
        self { ConfigsImpl() }
    }
    
    var networkSession: Factory<NetworkSession> {
        self { NetworkSessionImpl(urlSession: URLSession.shared) }
    }

    var networkManager: Factory<NetworkManager> { // unlike singleton frees memory when not used
        self {
            NetworkManagerImpl(networkSession: self.networkSession())
        }.shared
    }

    var networkConnectionManager: Factory<NetworkConnectionManager> {
        self { NetworkConnectionManager() }.singleton
    }

    var interceptorQueueResolver: Factory<InterceptorQueueResolver> {
        self { InterceptorQueueResolver() }.singleton
    }
    
//    var notificationsHandler: Factory<NotificationsHandler> {
//        self { NotificationsHandlerImpl() }.singleton
//    }
//
//    var notificationsService: Factory<NotificationsService> {
//        self {
//            NotificationsServiceImpl(
//                pushNotificationHandler: self.notificationsHandler.resolve() as! NotificationsHandlerInput
//            )
//        }.singleton
//    }

    // MARK: Screens

    var rootRouter: Factory<RootRouter> {
        self {
            RootRouterImpl(
                window: self.appWindow.resolve(),
                application: self.application.resolve()
            )
        }
    }

    var splashScreen: Factory<SplashScreen.Configurator> {
        self { SplashScreen.ConfiguratorImpl() }
    }

    // MARK: MAIN screens

    var mainTabsScreen: Factory<MainTabs.Configurator> {
        self { MainTabs.ConfiguratorImpl() }
    }

    var homeTabScreen: Factory<HomeScreen.Configurator> {
        self { HomeScreen.ConfiguratorImpl() }
    }

    var settingsTabScreen: Factory<SettingsScreen.Configurator> {
        self { SettingsScreen.ConfiguratorImpl() }
    }
}
