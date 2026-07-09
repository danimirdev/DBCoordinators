//
//  ItemListViewController.swift
//  UIKitExample
//
//  UIKit list screen. Emits events through a ScreenModule's subject — it holds
//  no navigation logic. The coordinator decides what each event does.
//

import UIKit
import Combine
import Coordinators

/// Events the catalog list emits. The screen never knows which coordinator
/// listens.
enum CatalogListEvent {
    case itemSelected(id: String)
    case showAbout
    case openDeepLink
}

/// Pairs the list view controller with its typed event stream. `screen`
/// returns the actual `UIViewController` so the coordinator can push it.
final class CatalogListModuleUIKit: ScreenModule {
    typealias Event = CatalogListEvent
    let onEventSubject = PassthroughSubject<CatalogListEvent, Never>()
    lazy var listViewController = ItemListViewController(events: onEventSubject)
    var screen: AnyObject { listViewController }
}

final class ItemListViewController: UITableViewController {

    private let events: PassthroughSubject<CatalogListEvent, Never>
    private let items = CatalogData.items

    init(events: PassthroughSubject<CatalogListEvent, Never>) {
        self.events = events
        super.init(style: .insetGrouped)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Catalog"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "info.circle"),
            style: .plain,
            target: self,
            action: #selector(didTapAbout)
        )
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
    }

    @objc private func didTapAbout() {
        events.send(.showAbout)
    }

    // MARK: - Table data

    override func numberOfSections(in tableView: UITableView) -> Int { 2 }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        section == 0 ? items.count : 1
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        section == 0 ? "Concepts" : nil
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var config = cell.defaultContentConfiguration()
        if indexPath.section == 0 {
            let item = items[indexPath.row]
            config.text = item.name
            config.secondaryText = item.subtitle
            cell.accessoryType = .disclosureIndicator
        } else {
            config.text = "Open deep link (list → detail → detail)"
            config.textProperties.color = view.tintColor
            cell.accessoryType = .none
        }
        cell.contentConfiguration = config
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.section == 0 {
            events.send(.itemSelected(id: items[indexPath.row].id))
        } else {
            events.send(.openDeepLink)
        }
    }
}
