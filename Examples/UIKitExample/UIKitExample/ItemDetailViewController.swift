//
//  ItemDetailViewController.swift
//  UIKitExample
//

import UIKit

final class ItemDetailViewController: UIViewController {

    private let item: CatalogItem

    init(item: CatalogItem) {
        self.item = item
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = item.name
        navigationItem.largeTitleDisplayMode = .never

        let subtitle = UILabel()
        subtitle.text = item.subtitle
        subtitle.font = .preferredFont(forTextStyle: .headline)
        subtitle.textColor = .secondaryLabel
        subtitle.numberOfLines = 0

        let detail = UILabel()
        detail.text = item.detail
        detail.font = .preferredFont(forTextStyle: .body)
        detail.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [subtitle, detail])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20)
        ])
    }
}
