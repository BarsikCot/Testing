import UIKit

final class TelegramChatsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let service = TelegramService.shared
    private let tableView = UITableView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Chats"
        view.backgroundColor = .systemBackground

        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 72

        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(refresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(newChat)
        )
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Log out",
            style: .plain,
            target: self,
            action: #selector(logout)
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(chatsDidChange),
            name: .telegramChatsDidChange,
            object: nil
        )
        service.loadChats()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func chatsDidChange() {
        tableView.reloadData()
    }

    @objc private func refresh() {
        service.loadChats { [weak self] error in
            self?.tableView.refreshControl?.endRefreshing()
            if let error = error {
                self?.showError(error)
            }
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        service.chats.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "chat")
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: "chat")
        let chat = service.chats[indexPath.row]
        cell.textLabel?.text = chat.title
        cell.textLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        var subtitle = chat.lastMessage?.text ?? "No messages"
        if let date = chat.lastMessage?.date {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .short
            subtitle += "  ·  " + formatter.string(from: date)
        }
        if chat.unreadCount > 0 {
            subtitle += "  ·  \(chat.unreadCount) unread"
        }
        cell.detailTextLabel?.text = subtitle
        cell.detailTextLabel?.numberOfLines = 2
        cell.detailTextLabel?.textColor = .secondaryLabel
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let chat = service.chats[indexPath.row]
        service.markChatAsRead(chat)
        navigationController?.pushViewController(TelegramChatViewController(chat: chat), animated: true)
    }

    @objc private func newChat() {
        let alert = UIAlertController(title: "Open public chat", message: "Enter a username", preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "@username"
            textField.autocapitalizationType = .none
            textField.autocorrectionType = .no
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Open", style: .default) { [weak self] _ in
            guard let self = self,
                  let username = alert.textFields?.first?.text else {
                return
            }
            self.service.searchPublicChat(username: username) { result in
                switch result {
                case .success(let chat):
                    self.navigationController?.pushViewController(
                        TelegramChatViewController(chat: chat),
                        animated: true
                    )
                case .failure(let error):
                    self.showError(error)
                }
            }
        })
        present(alert, animated: true)
    }

    @objc private func logout() {
        let alert = UIAlertController(title: "Log out?", message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Log out", style: .destructive) { [weak self] _ in
            self?.service.logout { result in
                if case .failure(let error) = result {
                    self?.showError(error)
                }
            }
        })
        present(alert, animated: true)
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(title: "Telegram", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
