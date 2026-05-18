/**
 * SplashViewController.swift
 *
 * Handles the initial app launch experience: Splash screen and Welcome screen.
 * These are the first two steps of the Onboarding flow (screens 1-2 of 42).
 * Fires a screen_view event on load and navigates to OnboardingViewController.
 */

import UIKit

/// Displays the NexusHub splash screen and brand welcome message on app launch.
class SplashViewController: UIViewController {

    // MARK: - UI Elements

    private let logoImageView: UIImageView = {
        let iv = UIImageView()
        iv.accessibilityIdentifier = "nexushub_splash_logo"
        iv.contentMode = .scaleAspectFit
        iv.backgroundColor = .systemBlue
        iv.layer.cornerRadius = 24
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let appNameLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_splash_app_name_label"
        lbl.text = "NexusHub"
        lbl.font = UIFont.systemFont(ofSize: 36, weight: .bold)
        lbl.textAlignment = .center
        lbl.textColor = .white
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let taglineLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_splash_tagline_label"
        lbl.text = "Seu superapp para compras e viagens"
        lbl.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        lbl.textAlignment = .center
        lbl.textColor = UIColor.white.withAlphaComponent(0.8)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let getStartedButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_splash_get_started_button"
        btn.setTitle("Começar", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        btn.backgroundColor = .white
        btn.setTitleColor(.systemBlue, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBlue
        setupLayout()
        getStartedButton.addTarget(self, action: #selector(getStartedTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Splash", screenClass: "SplashViewController")
    }

    // MARK: - Layout

    private func setupLayout() {
        [logoImageView, appNameLabel, taglineLabel, getStartedButton].forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -100),
            logoImageView.widthAnchor.constraint(equalToConstant: 100),
            logoImageView.heightAnchor.constraint(equalToConstant: 100),

            appNameLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 20),
            appNameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            taglineLabel.topAnchor.constraint(equalTo: appNameLabel.bottomAnchor, constant: 8),
            taglineLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            taglineLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            taglineLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            getStartedButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            getStartedButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            getStartedButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.8),
            getStartedButton.heightAnchor.constraint(equalToConstant: 54),
        ])
    }

    // MARK: - Actions

    @objc private func getStartedTapped() {
        AnalyticsManager.shared.logOnboardingStep(step: 1, stepName: "splash_cta")
        let vc = WelcomeViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: -

/**
 * WelcomeViewController.swift (embedded)
 *
 * Displays a brand welcome message after the splash screen (screen 2 of 42).
 * Contains feature highlights before the user proceeds to authentication.
 */
class WelcomeViewController: UIViewController {

    // MARK: - UI Elements

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_welcome_title_label"
        lbl.text = "Bem-vindo ao NexusHub"
        lbl.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        lbl.textAlignment = .center
        lbl.numberOfLines = 2
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let subtitleLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_welcome_subtitle_label"
        lbl.text = "Compre, viaje e gerencie tudo em um só lugar."
        lbl.font = UIFont.systemFont(ofSize: 16)
        lbl.textColor = .secondaryLabel
        lbl.textAlignment = .center
        lbl.numberOfLines = 3
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let loginButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_welcome_login_button"
        btn.setTitle("Fazer Login", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let registerButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_welcome_register_button"
        btn.setTitle("Criar Conta", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .medium)
        btn.setTitleColor(.systemBlue, for: .normal)
        btn.layer.cornerRadius = 14
        btn.layer.borderWidth = 1.5
        btn.layer.borderColor = UIColor.systemBlue.cgColor
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Bem-vindo"
        setupLayout()
        loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        registerButton.addTarget(self, action: #selector(registerTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Bem-vindo", screenClass: "WelcomeViewController")
    }

    // MARK: - Layout

    private func setupLayout() {
        [titleLabel, subtitleLabel, loginButton, registerButton].forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            loginButton.bottomAnchor.constraint(equalTo: registerButton.topAnchor, constant: -12),
            loginButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loginButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            loginButton.heightAnchor.constraint(equalToConstant: 54),

            registerButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            registerButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            registerButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            registerButton.heightAnchor.constraint(equalToConstant: 54),
        ])
    }

    // MARK: - Actions

    @objc private func loginTapped() {
        AnalyticsManager.shared.logEvent("welcome_login_tap")
        let vc = LoginViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func registerTapped() {
        AnalyticsManager.shared.logEvent("welcome_register_tap")
        let vc = RegisterViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}
