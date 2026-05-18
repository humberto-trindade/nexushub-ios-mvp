/**
 * RegisterViewController.swift
 *
 * Handles user registration and account recovery flows (screens 4-5 of 42):
 *   - RegisterViewController: new account creation with name, email, CPF, password
 *   - ForgotPasswordViewController: email-based password recovery
 *
 * All PII fields have explicit accessibilityIdentifiers for analytics audit detection.
 * Only non-PII data (method, step) is passed to analytics events.
 */

import UIKit

/// Manages the new account registration form.
class RegisterViewController: UIViewController {

    // MARK: - UI Elements

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_register_title_label"
        lbl.text = "Criar sua conta"
        lbl.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let fullNameField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_register_full_name_field"
        tf.accessibilityLabel = "Nome completo"
        tf.placeholder = "Nome completo"
        tf.textContentType = .name
        tf.autocapitalizationType = .words
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let emailField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_register_email_field"
        tf.accessibilityLabel = "E-mail"
        tf.placeholder = "E-mail"
        tf.keyboardType = .emailAddress
        tf.autocapitalizationType = .none
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let cpfField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_register_cpf_field"
        tf.accessibilityLabel = "CPF"
        tf.placeholder = "CPF (000.000.000-00)"
        tf.keyboardType = .numberPad
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let phoneField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_register_phone_field"
        tf.accessibilityLabel = "Telefone celular"
        tf.placeholder = "Telefone (WhatsApp)"
        tf.keyboardType = .phonePad
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let passwordField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_register_password_field"
        tf.accessibilityLabel = "Crie uma senha"
        tf.placeholder = "Crie uma senha"
        tf.isSecureTextEntry = true
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let confirmPasswordField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_register_confirm_password_field"
        tf.accessibilityLabel = "Confirmar senha"
        tf.placeholder = "Confirmar senha"
        tf.isSecureTextEntry = true
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let termsCheckbox: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_register_terms_checkbox"
        btn.setTitle("Aceito os Termos de Uso e Política de Privacidade", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 13)
        btn.setTitleColor(.secondaryLabel, for: .normal)
        btn.contentHorizontalAlignment = .left
        btn.titleLabel?.numberOfLines = 2
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let registerButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_register_submit_button"
        btn.setTitle("Criar Conta", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Registro"
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        let stack = UIStackView(arrangedSubviews: [
            titleLabel, fullNameField, emailField, cpfField, phoneField,
            passwordField, confirmPasswordField, termsCheckbox, registerButton
        ])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 32),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -32),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            fullNameField.heightAnchor.constraint(equalToConstant: 50),
            emailField.heightAnchor.constraint(equalToConstant: 50),
            cpfField.heightAnchor.constraint(equalToConstant: 50),
            phoneField.heightAnchor.constraint(equalToConstant: 50),
            passwordField.heightAnchor.constraint(equalToConstant: 50),
            confirmPasswordField.heightAnchor.constraint(equalToConstant: 50),
            registerButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        registerButton.addTarget(self, action: #selector(registerTapped), for: .touchUpInside)
        termsCheckbox.addTarget(self, action: #selector(termsTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Registro", screenClass: "RegisterViewController")
    }

    // MARK: - Actions

    @objc private func registerTapped() {
        // Only method is logged — no name, email, CPF, or phone.
        AnalyticsManager.shared.logSignUp(method: "email")
        let vc = OnboardingViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func termsTapped() {
        AnalyticsManager.shared.logEvent("terms_checkbox_tap")
    }
}

// MARK: -

/**
 * ForgotPasswordViewController.swift (embedded)
 *
 * Handles password recovery via email or SMS code (screen 5 of 42).
 */
class ForgotPasswordViewController: UIViewController {

    // MARK: - UI Elements

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_forgot_password_title_label"
        lbl.text = "Recuperar Senha"
        lbl.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let descriptionLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_forgot_password_description_label"
        lbl.text = "Informe seu e-mail ou telefone para receber o código de recuperação."
        lbl.font = UIFont.systemFont(ofSize: 14)
        lbl.textColor = .secondaryLabel
        lbl.numberOfLines = 0
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let emailOrPhoneField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_forgot_password_email_phone_field"
        tf.accessibilityLabel = "E-mail ou telefone"
        tf.placeholder = "E-mail ou Telefone"
        tf.keyboardType = .emailAddress
        tf.autocapitalizationType = .none
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let sendCodeButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_forgot_password_send_code_button"
        btn.setTitle("Enviar Código de Verificação", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Esqueci a Senha"
        [titleLabel, descriptionLabel, emailOrPhoneField, sendCodeButton].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),

            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            descriptionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            descriptionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            emailOrPhoneField.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 24),
            emailOrPhoneField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emailOrPhoneField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            emailOrPhoneField.heightAnchor.constraint(equalToConstant: 50),

            sendCodeButton.topAnchor.constraint(equalTo: emailOrPhoneField.bottomAnchor, constant: 20),
            sendCodeButton.leadingAnchor.constraint(equalTo: emailOrPhoneField.leadingAnchor),
            sendCodeButton.trailingAnchor.constraint(equalTo: emailOrPhoneField.trailingAnchor),
            sendCodeButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        sendCodeButton.addTarget(self, action: #selector(sendCodeTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Esqueci a Senha", screenClass: "ForgotPasswordViewController")
    }

    // MARK: - Actions

    @objc private func sendCodeTapped() {
        AnalyticsManager.shared.logEvent("forgot_password_code_request")
        let vc = OnboardingViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}
