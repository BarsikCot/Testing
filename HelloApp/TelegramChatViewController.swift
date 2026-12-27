import UIKit

final class TelegramChatViewController: UIViewController, UITableViewDataSource, UITextFieldDelegate {
    private let service = TelegramService.shared
    private let chat: TelegramChat
    private let tableView = UITableView()
    private let inputBar = UIView()
    private let inputField = UITextField()
    private let sendButton = UIButton(type: .system)
    private var inputBottomConstraint: NSLayoutConstraint?

    init(chat: TelegramChat) {
        self.chat = chat
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = chat.title
        view.backgroundColor = .systemBackground
        setupTable()
        setupInputBar()
        service.loadHistory(chatId: chat.id)
        service.markChatAsRead(chat)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(messagesDidChange(_:)),
            name: .telegramMessagesDidChange,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIKeyboard.willChangeFrameNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupTable() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
        tableView.separatorStyle = .none
    }

    private func setupInputBar() {
        inputBar.translatesAutoresizingMaskIntoConstraints = false
        inputBar.backgroundColor = .secondarySystemBackground
        view.addSubview(inputBar)

        inputField.translatesAutoresizingMaskIntoConstraints = false
        inputField.placeholder = "Message"
        inputField.borderStyle = .roundedRect
        inputField.returnKeyType = .send
        inputField.delegate = self
        inputBar.addSubview(inputField)

        sendButton.translatesAutoresizingMaskIntoConstraints = false
        sendButton.setTitle("Send", for: .normal)
        sendButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        sendButton.addTarget(self, action: #selector(send), for: .touchUpInside)
        inputBar.addSubview(sendButton)

        inputBottomConstraint = inputBar.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        NSLayoutConstraint.activate([
            inputBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            inputBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            inputBottomConstraint!,
            inputBar.heightAnchor.constraint(equalToConstant: 64),
            tableView.bottomAnchor.constraint(equalTo: inputBar.topAnchor),
            inputField.leadingAnchor.constraint(equalTo: inputBar.leadingAnchor, constant: 12),
            inputField.centerYAnchor.constraint(equalTo: inputBar.centerYAnchor),
            inputField.heightAnchor.constraint(equalToConstant: 40),
            sendButton.trailingAnchor.constraint(equalTo: inputBar.trailingAnchor, constant: -12),
            sendButton.centerYAnchor.constraint(equalTo: inputBar.centerYAnchor),
            sendButton.widthAnchor.constraint(equalToConstant: 64),
            inputField.trailingAnchor.constraint(equalTo: sendButton.leadingAnchor, constant: -8)
        ])
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        service.messages(forChatId: chat.id).count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let message = service.messages(forChatId: chat.id)[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "message")
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: "message")
        cell.selectionStyle = .none
        cell.textLabel?.text = message.text
        cell.textLabel?.numberOfLines = 0
        cell.textLabel?.textAlignment = message.isOutgoing ? .right : .left
        cell.textLabel?.textColor = message.isOutgoing ? .white : .label
        cell.detailTextLabel?.text = message.sendingState == "messageSendingStatePending" ? "Sending…" : ""
        cell.backgroundColor = message.isOutgoing ? .systemBlue : .secondarySystemBackground
        cell.contentView.backgroundColor = cell.backgroundColor
        return cell
    }

    @objc private func messagesDidChange(_ notification: Notification) {
        guard let chatId = notification.userInfo?["chatId"] as? NSNumber,
              chatId.int64Value == chat.id else {
            return
        }
        tableView.reloadData()
        scrollToBottom()
    }

    @objc private func send() {
        guard let text = inputField.text, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        sendButton.isEnabled = false
        service.sendMessage(chatId: chat.id, text: text) { [weak self] result in
            guard let self = self else {
                return
            }
            self.sendButton.isEnabled = true
            switch result {
            case .success:
                self.inputField.text = ""
                self.tableView.reloadData()
                self.scrollToBottom()
            case .failure(let error):
                self.showError(error)
            }
        }
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        send()
        return true
    }

    private func scrollToBottom() {
        let count = service.messages(forChatId: chat.id).count
        guard count > 0 else {
            return
        }
        let indexPath = IndexPath(row: count - 1, section: 0)
        tableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let frameValue = notification.userInfo?[UIKeyboard.frameEndUserInfoKey] as? NSValue,
              let durationValue = notification.userInfo?[UIKeyboard.animationDurationUserInfoKey] as? NSNumber,
              let curveValue = notification.userInfo?[UIKeyboard.animationCurveUserInfoKey] as? NSNumber else {
            return
        }
        let keyboardFrame = view.convert(frameValue.cgRectValue, from: nil)
        let overlap = max(0, view.bounds.maxY - keyboardFrame.minY)
        inputBottomConstraint?.constant = -overlap
        UIView.animate(
            withDuration: durationValue.doubleValue,
            delay: 0,
            options: UIView.animationOptions(curve: curveValue.uintValue)
        ) {
            self.view.layoutIfNeeded()
        }
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(title: "Telegram", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

private extension UIView.AnimationOptions {
    init(curve: UInt) {
        self.init(rawValue: curve << 16)
    }
}
