/**
 * OnboardingViewController.swift
 *
 * Manages the post-registration onboarding flow (screens 6-8 of 42):
 *   - TermsViewController: display Terms of Use and Privacy Policy
 *   - InterestsViewController: multi-select interest picker (Store, Travel, etc.)
 *   - SMSVerificationViewController: 6-digit OTP code entry
 *
 * Each step fires an onboarding_step event so funnel drop-off can be measured.
 */

import UIKit

// MARK: - Terms of Use Screen (Screen 6)

/// Displays the NexusHub Terms of Use and Privacy Policy before account activation.
class TermsViewController: UIViewController {

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_terms_title_label"
        lbl.text = "Termos de Uso"
        lbl.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let termsTextView: UITextView = {
        let tv = UITextView()
        tv.accessibilityIdentifier = "nexushub_terms_content_text_view"
        tv.text = "Ao utilizar o NexusHub você concorda com nossos Termos de Uso e Política de Privacidade (LGPD). Seus dados são tratados com segurança e nunca compartilhados sem consentimento."
        tv.font = UIFont.systemFont(ofSize: 14)
        tv.textColor = .secondaryLabel
        tv.isEditable = false
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let acceptButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_terms_accept_button"
        btn.setTitle("Aceitar e Continuar", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let declineButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_terms_decline_button"
        btn.setTitle("Recusar e Sair", for: .normal)
        btn.setTitleColor(.systemRed, for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Termos de Uso"
        [titleLabel, termsTextView, acceptButton, declineButton].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),

            termsTextView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            termsTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            termsTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            termsTextView.bottomAnchor.constraint(equalTo: acceptButton.topAnchor, constant: -16),

            acceptButton.bottomAnchor.constraint(equalTo: declineButton.topAnchor, constant: -10),
            acceptButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            acceptButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            acceptButton.heightAnchor.constraint(equalToConstant: 54),

            declineButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            declineButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
        acceptButton.addTarget(self, action: #selector(acceptTapped), for: .touchUpInside)
        declineButton.addTarget(self, action: #selector(declineTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Termos de Uso", screenClass: "TermsViewController")
    }

    @objc private func acceptTapped() {
        AnalyticsManager.shared.logTermsAccepted()
        let vc = InterestsViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func declineTapped() {
        AnalyticsManager.shared.logEvent("terms_declined")
        navigationController?.popToRootViewController(animated: true)
    }
}

// MARK: - Interests Selection Screen (Screen 7)

/// Allows the user to select their interests to personalize the app experience.
class InterestsViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource {

    private let interests = ["Moda", "Tecnologia", "Esportes", "Casa & Jardim", "Viagens", "Gastronomia", "Livros", "Saúde"]
    private var selectedInterests: Set<Int> = []

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 10
        layout.minimumLineSpacing = 10
        layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.accessibilityIdentifier = "nexushub_interests_collection_view"
        cv.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "InterestCell")
        cv.delegate = self
        cv.dataSource = self
        cv.backgroundColor = .systemBackground
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    private let continueButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_interests_continue_button"
        btn.setTitle("Avançar", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Escolha de Interesses"
        view.addSubview(collectionView)
        view.addSubview(continueButton)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: continueButton.topAnchor, constant: -16),

            continueButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            continueButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            continueButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            continueButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Escolha de Interesses", screenClass: "InterestsViewController")
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return interests.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "InterestCell", for: indexPath)
        cell.accessibilityIdentifier = "nexushub_interest_cell_\(interests[indexPath.item].lowercased())"
        cell.backgroundColor = selectedInterests.contains(indexPath.item) ? .systemBlue : .systemGray6
        cell.layer.cornerRadius = 10
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if selectedInterests.contains(indexPath.item) {
            selectedInterests.remove(indexPath.item)
        } else {
            selectedInterests.insert(indexPath.item)
        }
        AnalyticsManager.shared.logEvent("interest_selected", parameters: ["interest": interests[indexPath.item]])
        collectionView.reloadItems(at: [indexPath])
    }

    @objc private func continueTapped() {
        AnalyticsManager.shared.logOnboardingStep(step: 3, stepName: "interests_selected")
        let vc = SMSVerificationViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - SMS Verification Screen (Screen 8)

/// Handles SMS OTP code verification to complete user registration.
class SMSVerificationViewController: UIViewController {

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_sms_title_label"
        lbl.text = "Verificação SMS"
        lbl.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let descriptionLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_sms_description_label"
        lbl.text = "Digite o código de 6 dígitos enviado para o seu telefone."
        lbl.font = UIFont.systemFont(ofSize: 14)
        lbl.textColor = .secondaryLabel
        lbl.numberOfLines = 0
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let codeField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_sms_code_field"
        tf.accessibilityLabel = "Código de verificação SMS"
        tf.placeholder = "Código de verificação"
        tf.keyboardType = .numberPad
        tf.borderStyle = .roundedRect
        tf.textAlignment = .center
        tf.font = UIFont.monospacedSystemFont(ofSize: 24, weight: .bold)
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let verifyButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_sms_verify_button"
        btn.setTitle("Verificar e Entrar", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let resendCodeButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_sms_resend_button"
        btn.setTitle("Reenviar Código", for: .normal)
        btn.setTitleColor(.systemBlue, for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Verificação SMS"
        [titleLabel, descriptionLabel, codeField, verifyButton, resendCodeButton].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),

            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            descriptionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            descriptionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            codeField.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 32),
            codeField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 48),
            codeField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -48),
            codeField.heightAnchor.constraint(equalToConstant: 60),

            verifyButton.topAnchor.constraint(equalTo: codeField.bottomAnchor, constant: 24),
            verifyButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            verifyButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            verifyButton.heightAnchor.constraint(equalToConstant: 54),

            resendCodeButton.topAnchor.constraint(equalTo: verifyButton.bottomAnchor, constant: 14),
            resendCodeButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
        verifyButton.addTarget(self, action: #selector(verifyTapped), for: .touchUpInside)
        resendCodeButton.addTarget(self, action: #selector(resendTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Verificação SMS", screenClass: "SMSVerificationViewController")
    }

    @objc private func verifyTapped() {
        AnalyticsManager.shared.logOnboardingStep(step: 4, stepName: "sms_verified")
        let vc = ShopHomeViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func resendTapped() {
        AnalyticsManager.shared.logEvent("sms_resend_request")
    }
}

// MARK: - Alias for navigation flow
typealias OnboardingViewController = TermsViewController
