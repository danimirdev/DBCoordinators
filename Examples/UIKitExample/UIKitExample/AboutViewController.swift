//
//  AboutViewController.swift
//  UIKitExample
//
//  Presented modally by the coordinator via `NavigationContext.present`.
//

import UIKit

final class AboutViewController: UIViewController {

    private let onDone: () -> Void

    init(onDone: @escaping () -> Void) {
        self.onDone = onDone
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "About"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .done,
            target: self,
            action: #selector(didTapDone)
        )

        let icon = UIImageView(image: UIImage(systemName: "point.3.filled.connected.trianglepath.dotted"))
        icon.tintColor = view.tintColor
        icon.contentMode = .scaleAspectFit

        let title = UILabel()
        title.text = "DBCoordinators"
        title.font = .preferredFont(forTextStyle: .largeTitle)
        title.textAlignment = .center

        let body = UILabel()
        body.text = "Presented modally through `UIKitNavigationContext.present`. The coordinator owns dismissal via `dismiss(animated:)`."
        body.font = .preferredFont(forTextStyle: .body)
        body.textColor = .secondaryLabel
        body.textAlignment = .center
        body.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [icon, title, body])
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            icon.heightAnchor.constraint(equalToConstant: 56),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
    }

    @objc private func didTapDone() {
        onDone()
    }
}
