/**
 * LoginViewController.swift
 *
 * Handles user authentication (Login screen — screen 3 of 42).
 * Contains email and password PII fields with proper accessibilityIdentifiers.
 * Analytics events record the authentication method only — no credentials are sent.
 */

import UIKit

/// Manages the login form for returning NexusHub users.
class LoginViewController: UIViewController {

    // MARK: - UI Elements

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_login_title_label"
        lbl.text = "Entrar na sua conta"
        lbl.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let emailField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_login_email_field"
        tf.accessibilityLabel = "Campo de e-mail"
        tf.placeholder = "Digite seu e-mail"
        tf.keyboardType = .emailAddress
        tf.autocapitalizationType = .none
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let passwordField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_login_password_field"
        tf.accessibilityLabel = "Campo de senha"
        tf.placeholder = "Digite sua senha"
        tf.isSecureTextEntry = true
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let loginButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_login_submit_button"
        btn.setTitle("Entrar", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let forgotPasswordButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_login_forgot_password_button"
        btn.setTitle("Esqueci minha senha", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        btn.setTitleColor(.systemBlue, for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let googleLoginButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_login_google_button"
        btn.setTitle("Entrar com Google", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        btn.setTitleColor(.label, for: .normal)
        btn.layer.cornerRadius = 14
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.separator.cgColor
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Login"
        setupLayout()
        loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        forgotPasswordButton.addTarget(self, action: #selector(forgotPasswordTapped), for: .touchUpInside)
        googleLoginButton.addTarget(self, action: #selector(googleLoginTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Login", screenClass: "LoginViewController")
    }

    // MARK: - Layout

    private func setupLayout() {
        [titleLabel, emailField, passwordField, loginButton, forgotPasswordButton, googleLoginButton]
            .forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),

            emailField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 28),
            emailField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emailField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            emailField.heightAnchor.constraint(equalToConstant: 50),

            passwordField.topAnchor.constraint(equalTo: emailField.bottomAnchor, constant: 14),
            passwordField.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            passwordField.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            passwordField.heightAnchor.constraint(equalToConstant: 50),

            forgotPasswordButton.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 8),
            forgotPasswordButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            loginButton.topAnchor.constraint(equalTo: forgotPasswordButton.bottomAnchor, constant: 24),
            loginButton.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            loginButton.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            loginButton.heightAnchor.constraint(equalToConstant: 54),

            googleLoginButton.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: 14),
            googleLoginButton.leadingAnchor.constraint(equalTo: loginButton.leadingAnchor),
            googleLoginButton.trailingAnchor.constraint(equalTo: loginButton.trailingAnchor),
            googleLoginButton.heightAnchor.constraint(equalToConstant: 50),
        ])
    }

    // MARK: - Actions

    @objc private func loginTapped() {
        // NOTE: Only method is logged — never log email or password.
        AnalyticsManager.shared.logLogin(method: "email")
        let vc = ShopHomeViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func forgotPasswordTapped() {
        AnalyticsManager.shared.logEvent("forgot_password_tap", parameters: ["screen": "login"])
        let vc = ForgotPasswordViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func googleLoginTapped() {
        AnalyticsManager.shared.logLogin(method: "google")
        let vc = ShopHomeViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}
