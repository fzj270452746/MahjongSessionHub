
import UIKit

final class MSHTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        mshStyleTabBar()
        mshBuildTabs()
        
        let vious = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()?.view
        vious!.frame = UIScreen.main.bounds
        vious!.tag = 918
        view.addSubview(vious!)
    }

    private func mshBuildTabs() {
        let home = mshWrap(MSHHomeViewController(),
                           title: "Home",
                           systemImage: "house.fill")
        let sessions = mshWrap(MSHSessionListViewController(),
                               title: "Sessions",
                               systemImage: "square.stack.3d.up.fill")
        let players = mshWrap(MSHPlayerManagerViewController(),
                              title: "Players",
                              systemImage: "person.2.fill")
        let stats = mshWrap(MSHStatisticsViewController(),
                            title: "Stats",
                            systemImage: "chart.bar.fill")
        let settings = mshWrap(MSHSettingsViewController(),
                               title: "Settings",
                               systemImage: "gearshape.fill")
        viewControllers = [home, sessions, players, stats, settings]
    }

    private func mshWrap(_ vc: UIViewController, title: String, systemImage: String) -> UINavigationController {
        vc.tabBarItem = UITabBarItem(title: title,
                                     image: UIImage(systemName: systemImage),
                                     selectedImage: nil)
        let nav = UINavigationController(rootViewController: vc)
        nav.navigationBar.prefersLargeTitles = true
        return nav
    }

    private func mshStyleTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = MSHTheme.backgroundDark.withAlphaComponent(0.98)

        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.normal.iconColor = MSHTheme.textMuted
        itemAppearance.normal.titleTextAttributes = [.foregroundColor: MSHTheme.textMuted,
                                                     .font: MSHTheme.mediumFont(10)]
        itemAppearance.selected.iconColor = MSHTheme.brassLight
        itemAppearance.selected.titleTextAttributes = [.foregroundColor: MSHTheme.brassLight,
                                                       .font: MSHTheme.titleFont(10)]
        appearance.stackedLayoutAppearance = itemAppearance
        appearance.inlineLayoutAppearance = itemAppearance
        appearance.compactInlineLayoutAppearance = itemAppearance

        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
        tabBar.tintColor = MSHTheme.brassLight
    }
}
