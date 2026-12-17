//
//  MainViewController.swift
//  Cantoboard
//
//  Created by Alex Man on 16/10/21.
//

import UIKit
import CantoboardFramework

class MainViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UIViewControllerTransitioningDelegate {
    var tableView: UITableView!
    var settings: Settings {
        get { Settings.cached }
        set {
            Settings.save(newValue)
            
            if let inputCell = self.tableView.cellForRow(at: [2, 0]) as? InputTableViewCell {
                inputCell.hideKeyboard()
            }
        }
    }
    var sections: [Section] = Settings.buildSections()
    var aboutCells: [(title: String, image: UIImage, action: () -> ())]!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Cantoboard"
        configureNavigationBarWithHKAttributes()
        tableView = createFullScreenTableView(delegate: self, dataSource: self)
        tableView.sectionHeaderHeight = UITableView.automaticDimension
        tableView.estimatedSectionHeaderHeight = 48
        
        NotificationCenter.default.addObserver(self, selector: #selector(appMovedToBackground), name: UIApplication.willEnterForegroundNotification, object: nil)
        
        aboutCells = [
            (LocalizedStrings.other_onboarding, CellImage.onboarding, {
                let onboarding = UINavigationController(rootViewController: OnboardingViewController())
                onboarding.modalPresentationStyle = .fullScreen
                onboarding.navigationBar.setBackgroundImage(UIImage(), for: UIBarMetrics.default)
                onboarding.navigationBar.shadowImage = UIImage()
                onboarding.navigationBar.isTranslucent = true
                self.present(onboarding, animated: true, completion: nil)
            }),
            (LocalizedStrings.other_faq, CellImage.faq, { self.navigationController?.pushViewController(FaqViewController(), animated: true) }),
            (LocalizedStrings.other_about, CellImage.about, { self.navigationController?.pushViewController(AboutViewController(), animated: true) }),
        ]
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !UserDefaults.standard.bool(forKey: "init") {
            aboutCells[0].action()
        }
    }
    
    @objc func appMovedToBackground() {
        settings = Settings.reload()
        sections = Settings.buildSections()
        tableView.reloadData()
    }
    
    func numberOfSections(in tableView: UITableView) -> Int { Keyboard.isEnabled ? sections.count + 3 : 2 }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 1
        case 1: return aboutCells.count
        case 2: return 1
        default:
            let sectionId = section - 3
            guard 0 <= sectionId && sectionId < sections.count else { return 0 }
            return sections[sectionId].options.count
        }
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return LocalizedStrings.installCantoboard
        case 1: return nil
        case 2: return LocalizedStrings.testKeyboard
        default: return sections[section - 3].header
        }
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard section >= 3,
              let title = self.tableView(tableView, titleForHeaderInSection: section) else { return nil }
        return makeSettingsHeaderView(title: title)
    }
    
    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        switch section {
        case 0: return LocalizedStrings.installCantoboard_description
        default: return nil
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0: return UITableViewCell(tintedTitle: LocalizedStrings.installCantoboard_settings, image: CellImage.settings)
        case 1: return UITableViewCell(tintedTitle: aboutCells[indexPath.row].title, image: aboutCells[indexPath.row].image)
        case 2: return InputTableViewCell(tableView: tableView)
        default: return sections[indexPath.section - 3].options[indexPath.row].dequeueCell(with: self)
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch indexPath.section {
        case 0:
            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsURL, options: [:], completionHandler: nil)
            }
        case 1: aboutCells[indexPath.row].action()
        case 2: (tableView.cellForRow(at: indexPath) as? InputTableViewCell)?.showKeyboard()
        default: showDescription(of: sections[indexPath.section - 3].options[indexPath.row])
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        (view as? UITableViewHeaderFooterView)?.textLabel?.attributedText = self.tableView(tableView, titleForHeaderInSection: section)?.toHKAttributedString
    }
    
    func tableView(_ tableView: UITableView, willDisplayFooterView view: UIView, forSection section: Int) {
        (view as? UITableViewHeaderFooterView)?.textLabel?.attributedText = self.tableView(tableView, titleForFooterInSection: section)?.toHKAttributedString
    }

    private func makeSettingsHeaderView(title: String) -> UIView {
        let headerView = UIView()
        headerView.backgroundColor = .clear
        headerView.layoutMargins = UIEdgeInsets(top: 8, left: 20, bottom: 10, right: 20)

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true

        var attributes = String.HKAttribute
        let baseFont = UIFont.systemFont(ofSize: 24, weight: .semibold)
        attributes[.font] = UIFontMetrics(forTextStyle: .title3).scaledFont(for: baseFont)
        attributes[.foregroundColor] = UIColor.label
        label.attributedText = NSAttributedString(string: title, attributes: attributes)

        headerView.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: headerView.layoutMarginsGuide.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: headerView.layoutMarginsGuide.trailingAnchor),
            label.topAnchor.constraint(equalTo: headerView.layoutMarginsGuide.topAnchor),
            label.bottomAnchor.constraint(equalTo: headerView.layoutMarginsGuide.bottomAnchor),
        ])

        return headerView
    }
    
    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
        return DescriptionPresentationController(presentedViewController: presented, presenting: presentingViewController)
    }
    
    func showDescription(of option: Option) {
        guard option.videoUrl != nil || option.description != nil else { return }
        
        let description = UINavigationController(rootViewController: DescriptionViewController(option: option))
        description.modalPresentationStyle = .custom
        description.transitioningDelegate = self
        present(description, animated: true, completion: nil)
    }
}

class CellImage {
    private static let configuration = UIImage.SymbolConfiguration(pointSize: 20)
    private static let bundle = Bundle(for: CellImage.self)
    private static func imageAssets(_ key: String) -> UIImage {
        UIImage(systemName: key, withConfiguration: configuration) ??
            UIImage(named: key, in: bundle, with: configuration) ??
            UIImage()
    }
    
    static let settings = imageAssets("gearshape")
    static let onboarding = imageAssets("arrow.uturn.right.circle")
    static let faq = imageAssets("questionmark.circle")
    static let about = imageAssets("info.circle")
    static let learn = imageAssets("graduationcap")
    static let sourceCode = imageAssets("chevron.left.forwardslash.chevron.right")
    static let repository = imageAssets("book.closed")
    static let telegram = imageAssets("paperplane")
    static let email = imageAssets("envelope")
    static let rate = imageAssets("bubble.and.pencil")
    static let team = imageAssets("person.3")
}
