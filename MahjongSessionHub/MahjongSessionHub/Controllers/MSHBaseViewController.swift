//
//  MSHBaseViewController.swift
//  MahjongSessionHub
//
//  Base class applying the dark mahjong-table background + shared nav styling.
//

import UIKit

class MSHBaseViewController: UIViewController {

    private var gradientLayer: CAGradientLayer?

    override func viewDidLoad() {
        super.viewDidLoad()
        MSHTheme.applyTableBackground(to: view)
        gradientLayer = view.layer.sublayers?.first { $0.name == "mshTableGradient" } as? CAGradientLayer
        mshStyleNavBar()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer?.frame = view.bounds
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    private func mshStyleNavBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = MSHTheme.tableGreen.withAlphaComponent(0.85)
        appearance.titleTextAttributes = [
            .foregroundColor: MSHTheme.textPrimary,
            .font: MSHTheme.titleFont(18)
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: MSHTheme.textPrimary,
            .font: MSHTheme.displayFont(30)
        ]
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = MSHTheme.brassLight
    }
}
