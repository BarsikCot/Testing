import UIKit

final class TelegramLoginViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let stackView = UIStackView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let statusLabel = UILabel()
    private let phoneTextField = UITextField()
    private let codeTextField = UITextField()
    private let passwordTextField = UITextField()
    private let firstNameTextField = UITextField()
    private let lastNameTextField = UITextField()
    private let primaryButton = UIButton(type: .system)
    private let secondaryButton = UIButton(type: .system)
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    private let errorLabel = UILabel()
    private var isBusy = false
    private var localError: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupViews()
        render()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(authorizationDidChange),
            name: .telegramAuthorizationDidChange,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupViews() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])

        stackView.axis = .vertical
        stackView.spacing = 14
        stackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stackView)

        titleLabel.text = "KissClient Telegram"
        titleLabel.font = .systemFont(ofSize: 30, weight: .bold)
        titleLabel.textAlignment = .center

        subtitleLabel.text = "Native MTProto client powered by TDLib"
        subtitleLabel.font = .systemFont(ofSize: 15)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0

        statusLabel.font = .systemFont(ofSize: 16)
        statusLabel.textColor = .secondaryLabel
        statusLabel.numberOfLines = 0

        configureTextField(phoneTextField, placeholder: "Phone number (+1 555 123 4567)")
        phoneTextField.keyboardType = .phonePad
        phoneTextField.textContentType = .telephoneNumber

        configureTextField(codeTextField, placeholder: "Authentication code")
        codeTextField.keyboardType = .numberPad
        codeTextField.textContentType = .oneTimeCode

        configureTextField(passwordTextField, placeholder: "2-step verification password")
        passwordTextField.isSecureTextEntry = true
        passwordTextField.textContentType = .password

        configureTextField(firstNameTextField, placeholder: "First name")
        firstNameTextField.textContentType = .givenName
        configureTextField(lastNameTextField, placeholder: "Last name")
        lastNameTextField.textContentType = .familyName

        configureButton(primaryButton, title: "Continue")
        primaryButton.addTarget(self, action: #selector(primaryAction), for: .touchUpInside)
        configureButton(secondaryButton, title: "Try again", filled: false)
        secondaryButton.addTarget(self, action: #selector(secondaryAction), for: .touchUpInside)

        activityIndicator.hidesWhenStopped = true
        errorLabel.font = .systemFont(ofSize: 14)
        errorLabel.textColor = .systemRed
        errorLabel.numberOfLines = 0

        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(subtitleLabel)
        stackView.addArrangedSubview(statusLabel)
        stackView.addArrangedSubview(phoneTextField)
        stackView.addArrangedSubview(codeTextField)
        stackView.addArrangedSubview(passwordTextField)
        stackView.addArrangedSubview(firstNameTextField)
        stackView.addArrangedSubview(lastNameTextField)
        stackView.addArrangedSubview(activityIndicator)
        stackView.addArrangedSubview(primaryButton)
        stackView.addArrangedSubview(secondaryButton)
        stackView.addArrangedSubview(errorLabel)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 32),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 24),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -24),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -32),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -48)
        ])
    }

    private func configureTextField(_ textField: UITextField, placeholder: String) {
        textField.placeholder = placeholder
        textField.borderStyle = .roundedRect
        textField.font = .systemFont(ofSize: 17)
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        textField.returnKeyType = .next
    }

    private func configureButton(_ button: UIButton, title: String, filled: Bool = true) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        button.layer.cornerRadius = 12
        if filled {
            button.backgroundColor = .systemBlue
            button.setTitleColor(.white, for: .normal)
        } else {
            button.setTitleColor(.systemBlue, for: .normal)
        }
    }

    @objc private func authorizationDidChange() {
        render()
    }

    private func render() {
        let state = TelegramService.shared.authorizationState
        localError = nil

        phoneTextField.isHidden = !isPhoneFieldVisible(state)
        codeTextField.isHidden = !isCodeFieldVisible(state)
        passwordTextField.isHidden = state != .waitingForPassword
        firstNameTextField.isHidden = state != .waitingForRegistration
        lastNameTextField.isHidden = state != .waitingForRegistration

        var status = ""
        var primaryTitle: String?
        var secondaryTitle: String?
        var showActivity = false

        switch state {
        case .loading:
            status = "Connecting to Telegram…"
            showActivity = true
        case .waitingForPhoneNumber:
            status = "Enter your phone number in international format."
            primaryTitle = "Send code"
        case .waitingForCode(let phoneNumber):
            status = "Enter the code sent to Telegram"
            if let phoneNumber = phoneNumber, !phoneNumber.isEmpty {
                status += " to \(phoneNumber)"
            }
            status += "."
            primaryTitle = "Verify code"
            secondaryTitle = "Send a new code"
        case .waitingForPassword:
            status = "Enter your two-step verification password."
            primaryTitle = "Unlock"
        case .waitingForRegistration:
            status = "Finish creating your Telegram account."
            primaryTitle = "Create account"
        case .ready:
            status = "Signed in."
        case .unsupported(let message), .failed(let message):
            status = message
            primaryTitle = "Try again"
        }

        statusLabel.text = status
        primaryButton.isHidden = primaryTitle == nil || showActivity
        primaryButton.setTitle(primaryTitle, for: .normal)
        secondaryButton.isHidden = secondaryTitle == nil
        secondaryButton.setTitle(secondaryTitle, for: .normal)
        if showActivity || isBusy {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        primaryButton.isEnabled = !isBusy
        secondaryButton.isEnabled = !isBusy
        errorLabel.text = localError
        errorLabel.isHidden = localError == nil
    }

    private func isPhoneFieldVisible(_ state: TelegramAuthorizationState) -> Bool {
        switch state {
        case .waitingForPhoneNumber, .waitingForCode:
            return true
        default:
            return false
        }
    }

    private func isCodeFieldVisible(_ state: TelegramAuthorizationState) -> Bool {
        if case .waitingForCode = state {
            return true
        }
        return false
    }

    @objc private func primaryAction() {
        localError = nil
        let state = TelegramService.shared.authorizationState
        switch state {
        case .waitingForPhoneNumber:
            submitPhoneNumber()
        case .waitingForCode:
            submitCode()
        case .waitingForPassword:
            submitPassword()
        case .waitingForRegistration:
            register()
        case .unsupported, .failed:
            TelegramService.shared.retry()
        default:
            break
        }
    }

    @objc private func secondaryAction() {
        guard case .waitingForCode = TelegramService.shared.authorizationState else {
            TelegramService.shared.retry()
            return
        }
        submitPhoneNumber()
    }

    private func submitPhoneNumber() {
        guard let phoneNumber = phoneTextField.text else {
            return
        }
        setBusy(true)
        TelegramService.shared.submitPhoneNumber(phoneNumber) { [weak self] result in
            guard let self = self else {
                return
            }
            self.setBusy(false)
            if case .failure(let error) = result {
                self.localError = error.localizedDescription
            }
            self.renderPreservingError()
        }
    }

    private func submitCode() {
        guard let code = codeTextField.text else {
            return
        }
        setBusy(true)
        TelegramService.shared.submitCode(code) { [weak self] result in
            guard let self = self else {
                return
            }
            self.setBusy(false)
            if case .failure(let error) = result {
                self.localError = error.localizedDescription
            }
            self.renderPreservingError()
        }
    }

    private func submitPassword() {
        guard let password = passwordTextField.text else {
            return
        }
        setBusy(true)
        TelegramService.shared.submitPassword(password) { [weak self] result in
            guard let self = self else {
                return
            }
            self.setBusy(false)
            if case .failure(let error) = result {
                self.localError = error.localizedDescription
            }
            self.renderPreservingError()
        }
    }

    private func register() {
        setBusy(true)
        TelegramService.shared.register(
            firstName: firstNameTextField.text ?? "",
            lastName: lastNameTextField.text ?? ""
        ) { [weak self] result in
            guard let self = self else {
                return
            }
            self.setBusy(false)
            if case .failure(let error) = result {
                self.localError = error.localizedDescription
            }
            self.renderPreservingError()
        }
    }

    private func setBusy(_ busy: Bool) {
        isBusy = busy
        primaryButton.isEnabled = !busy
        secondaryButton.isEnabled = !busy
        if busy {
            activityIndicator.startAnimating()
        } else if TelegramService.shared.authorizationState != .loading {
            activityIndicator.stopAnimating()
        }
    }

    private func renderPreservingError() {
        let error = localError
        render()
        localError = error
        errorLabel.text = error
        errorLabel.isHidden = error == nil
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let frameValue = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue,
              let durationValue = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber,
              let curveValue = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? NSNumber else {
            return
        }
        let keyboardFrame = view.convert(frameValue.cgRectValue, from: nil)
        let overlap = max(CGFloat(0), view.bounds.maxY - keyboardFrame.minY)
        scrollView.contentInset.bottom = overlap
        scrollView.verticalScrollIndicatorInsets.bottom = overlap
        UIView.animate(
            withDuration: durationValue.doubleValue,
            delay: 0,
            options: UIView.AnimationOptions(rawValue: curveValue.uintValue << 16)
        ) {
            self.view.layoutIfNeeded()
        }
    }
}
