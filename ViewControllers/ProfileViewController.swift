/**
 * ProfileViewController.swift
 *
 * Manages the user profile and settings section (screens 33-42 of 42):
 *   - ProfileViewController: main profile page with user info and quick actions
 *   - OrdersHistoryViewController: list of all past orders
 *   - SettingsViewController: grouped settings with account, notifications, privacy
 *   - ChangePasswordViewController: secure password update form
 *   - NotificationsViewController: push and email notification preferences
 *   - LanguageViewController: app language selector
 *   - PrivacyPolicyViewController: LGPD / privacy policy content
 *   - FAQViewController: frequently asked questions accordion
 *   - SupportChatViewController: in-app support chat interface
 *   - EditProfileViewController: user data editor including PII fields
 */

import UIKit

// MARK: - Profile Main (Screen 33)

/// Displays the user's main profile page with account info and navigation shortcuts.
class ProfileViewController: UIViewController {

    private let avatarView: UIView = {
        let v = UIView()
        v.accessibilityIdentifier = "nexushub_profile_avatar_view"
        v.backgroundColor = .systemGray4
        v.layer.cornerRadius = 40
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let userNameLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_profile_user_name_label"
        lbl.text = "Humberto Trindade"
        lbl.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let userEmailLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_profile_user_email_label"
        lbl.text = "humberto@nexushub.com"
        lbl.font = UIFont.systemFont(ofSize: 14)
        lbl.textColor = .secondaryLabel
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let editProfileButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_profile_edit_profile_button"
        btn.setTitle("Editar Perfil", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.systemBlue.cgColor
        btn.layer.cornerRadius = 10
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private lazy var menuTableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_profile_menu_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "ProfileMenuCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let logoutButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_profile_logout_button"
        btn.setTitle("Sair da Conta", for: .normal)
        btn.setTitleColor(.systemRed, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let menuItems: [(String, String, String)] = [
        ("Meus Pedidos", "bag", "my_orders"),
        ("Alterar Senha", "lock", "change_password"),
        ("Notificações", "bell", "notifications"),
        ("Idioma", "globe", "language"),
        ("LGPD / Privacidade", "hand.raised", "privacy"),
        ("FAQ / Ajuda", "questionmark.circle", "faq"),
        ("Falar com Suporte", "message", "support"),
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Perfil do Usuário"
        [avatarView, userNameLabel, userEmailLabel, editProfileButton, menuTableView, logoutButton].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            avatarView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            avatarView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            avatarView.widthAnchor.constraint(equalToConstant: 80),
            avatarView.heightAnchor.constraint(equalToConstant: 80),

            userNameLabel.topAnchor.constraint(equalTo: avatarView.bottomAnchor, constant: 12),
            userNameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            userEmailLabel.topAnchor.constraint(equalTo: userNameLabel.bottomAnchor, constant: 4),
            userEmailLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            editProfileButton.topAnchor.constraint(equalTo: userEmailLabel.bottomAnchor, constant: 12),
            editProfileButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            editProfileButton.widthAnchor.constraint(equalToConstant: 120),
            editProfileButton.heightAnchor.constraint(equalToConstant: 34),

            menuTableView.topAnchor.constraint(equalTo: editProfileButton.bottomAnchor, constant: 20),
            menuTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            menuTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            menuTableView.bottomAnchor.constraint(equalTo: logoutButton.topAnchor, constant: -12),

            logoutButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            logoutButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
        editProfileButton.addTarget(self, action: #selector(editProfileTapped), for: .touchUpInside)
        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Perfil do Usuário", screenClass: "ProfileViewController")
    }

    @objc private func editProfileTapped() {
        AnalyticsManager.shared.logEvent("edit_profile_tap")
        let vc = EditProfileViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func logoutTapped() {
        AnalyticsManager.shared.logEvent("logout_tap")
    }
}

extension ProfileViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { menuItems.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileMenuCell", for: indexPath)
        let item = menuItems[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_profile_menu_\(item.2)"
        cell.textLabel?.text = item.0
        cell.imageView?.image = UIImage(systemName: item.1)
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = menuItems[indexPath.row]
        AnalyticsManager.shared.logEvent("profile_menu_tap", parameters: ["menu_item": item.2])
        switch item.2 {
        case "my_orders": navigationController?.pushViewController(OrdersHistoryViewController(), animated: true)
        case "change_password": navigationController?.pushViewController(ChangePasswordViewController(), animated: true)
        case "notifications": navigationController?.pushViewController(NotificationsViewController(), animated: true)
        case "language": navigationController?.pushViewController(LanguageViewController(), animated: true)
        case "privacy": navigationController?.pushViewController(PrivacyPolicyViewController(), animated: true)
        case "faq": navigationController?.pushViewController(FAQViewController(), animated: true)
        case "support": navigationController?.pushViewController(SupportChatViewController(), animated: true)
        default: break
        }
    }
}

// MARK: - Orders History (Screen 34)

/// Lists all past purchase orders for the user.
class OrdersHistoryViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let orders = [
        ("Pedido #NH-00123", "Entregue · R$ 1.549,80", "nh_00123"),
        ("Pedido #NH-00098", "Em Transporte · R$ 349,90", "nh_00098"),
        ("Pedido #NH-00071", "Cancelado · R$ 2.799,00", "nh_00071"),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_orders_history_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "OrderCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Meus Pedidos"
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logViewOrders()
        AnalyticsManager.shared.logScreenView(screenName: "Meus Pedidos", screenClass: "OrdersHistoryViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { orders.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OrderCell", for: indexPath)
        let order = orders[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_order_cell_\(order.2)"
        cell.textLabel?.text = order.0
        cell.detailTextLabel?.text = order.1
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let order = orders[indexPath.row]
        AnalyticsManager.shared.logSelectContent(contentType: "order", itemId: order.2)
    }
}

// MARK: - Change Password (Screen 35)

/// Allows the user to update their account password securely.
class ChangePasswordViewController: UIViewController {

    private let currentPasswordField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_change_password_current_field"
        tf.accessibilityLabel = "Senha atual"
        tf.placeholder = "Senha atual"
        tf.isSecureTextEntry = true
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let newPasswordField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_change_password_new_field"
        tf.accessibilityLabel = "Nova senha"
        tf.placeholder = "Nova senha"
        tf.isSecureTextEntry = true
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let confirmNewPasswordField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_change_password_confirm_field"
        tf.accessibilityLabel = "Confirmar nova senha"
        tf.placeholder = "Confirmar nova senha"
        tf.isSecureTextEntry = true
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let saveButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_change_password_save_button"
        btn.setTitle("Salvar Nova Senha", for: .normal)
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
        title = "Alterar Senha"
        let stack = UIStackView(arrangedSubviews: [currentPasswordField, newPasswordField, confirmNewPasswordField, saveButton])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            currentPasswordField.heightAnchor.constraint(equalToConstant: 50),
            newPasswordField.heightAnchor.constraint(equalToConstant: 50),
            confirmNewPasswordField.heightAnchor.constraint(equalToConstant: 50),
            saveButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Alterar Senha", screenClass: "ChangePasswordViewController")
    }

    @objc private func saveTapped() {
        // Never log password values — only the action.
        AnalyticsManager.shared.logEvent("password_change_attempt")
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - Notifications (Screen 36)

/// Allows the user to manage push and email notification preferences.
class NotificationsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let notificationSettings = [
        ("Promoções e Ofertas", "notifications_promo"),
        ("Status de Pedidos", "notifications_orders"),
        ("Atualizações de Viagem", "notifications_travel"),
        ("Novidades do NexusHub", "notifications_news"),
        ("E-mails de Marketing", "notifications_email_marketing"),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_notifications_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "NotifCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Notificações"
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Notificações", screenClass: "NotificationsViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { notificationSettings.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NotifCell", for: indexPath)
        let setting = notificationSettings[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_notification_toggle_\(setting.1)"
        cell.textLabel?.text = setting.0
        let toggle = UISwitch()
        toggle.accessibilityIdentifier = "nexushub_notification_switch_\(setting.1)"
        toggle.isOn = true
        cell.accessoryView = toggle
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - Language (Screen 37)

/// Allows the user to change the app's display language.
class LanguageViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let languages = [
        ("Português (Brasil)", "pt_BR"),
        ("English (US)", "en_US"),
        ("Español", "es_ES"),
        ("Français", "fr_FR"),
        ("Deutsch", "de_DE"),
    ]
    private var selectedRow = 0

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_language_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "LangCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Idioma"
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Idioma", screenClass: "LanguageViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { languages.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LangCell", for: indexPath)
        let lang = languages[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_language_cell_\(lang.1)"
        cell.textLabel?.text = lang.0
        cell.accessoryType = indexPath.row == selectedRow ? .checkmark : .none
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        selectedRow = indexPath.row
        AnalyticsManager.shared.logEvent("language_changed", parameters: ["language": languages[indexPath.row].1])
        tableView.reloadData()
    }
}

// MARK: - Privacy Policy (Screen 38)

/// Displays the app's LGPD-compliant Privacy Policy.
class PrivacyPolicyViewController: UIViewController {

    private let textView: UITextView = {
        let tv = UITextView()
        tv.accessibilityIdentifier = "nexushub_privacy_policy_content_view"
        tv.text = "NexusHub respeita sua privacidade em conformidade com a LGPD (Lei 13.709/2018). Seus dados pessoais são coletados apenas com sua autorização e utilizados para melhorar sua experiência no aplicativo. Você tem o direito de acessar, corrigir e solicitar a exclusão dos seus dados a qualquer momento."
        tv.font = UIFont.systemFont(ofSize: 15)
        tv.isEditable = false
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let deleteAccountButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_privacy_delete_account_button"
        btn.setTitle("Solicitar Exclusão de Dados", for: .normal)
        btn.setTitleColor(.systemRed, for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "LGPD / Privacidade"
        view.addSubview(textView)
        view.addSubview(deleteAccountButton)
        NSLayoutConstraint.activate([
            textView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            textView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            textView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            textView.bottomAnchor.constraint(equalTo: deleteAccountButton.topAnchor, constant: -12),
            deleteAccountButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            deleteAccountButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
        deleteAccountButton.addTarget(self, action: #selector(deleteAccountTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logViewPrivacyPolicy()
        AnalyticsManager.shared.logScreenView(screenName: "LGPD/Privacidade", screenClass: "PrivacyPolicyViewController")
    }

    @objc private func deleteAccountTapped() {
        AnalyticsManager.shared.logEvent("delete_account_request")
    }
}

// MARK: - FAQ (Screen 39)

/// Displays a list of frequently asked questions with expandable answers.
class FAQViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let faqs = [
        ("Como rastrear meu pedido?", "Acesse Meus Pedidos > selecione o pedido > clique em Rastrear."),
        ("Posso cancelar uma viagem?", "Sim, até 24h antes do embarque. Acesse Meus Check-ins > Cancelar."),
        ("Como alterar meu e-mail?", "Acesse Editar Perfil e atualize o campo de e-mail."),
        ("O NexusHub aceita PIX?", "Sim! Na etapa de pagamento, selecione 'Pagar com PIX'."),
        ("Como falar com um atendente?", "Acesse Suporte > Chat ao Vivo para atendimento imediato."),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_faq_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "FAQCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "FAQ"
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "FAQ", screenClass: "FAQViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { faqs.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FAQCell", for: indexPath)
        cell.accessibilityIdentifier = "nexushub_faq_item_\(indexPath.row)"
        cell.textLabel?.text = faqs[indexPath.row].0
        cell.textLabel?.numberOfLines = 2
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        AnalyticsManager.shared.logEvent("faq_item_expanded", parameters: ["question_index": indexPath.row])
    }
}

// MARK: - Support Chat (Screen 40)

/// Provides an in-app live support chat interface.
class SupportChatViewController: UIViewController {

    private let chatPlaceholderLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_support_chat_placeholder_label"
        lbl.text = "Aguardando atendente..."
        lbl.font = UIFont.systemFont(ofSize: 16)
        lbl.textColor = .secondaryLabel
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let messageField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_support_chat_message_field"
        tf.accessibilityLabel = "Digite sua mensagem"
        tf.placeholder = "Digite sua mensagem..."
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let sendMessageButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_support_chat_send_button"
        btn.accessibilityLabel = "Enviar mensagem"
        btn.setImage(UIImage(systemName: "paperplane.fill"), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let rateServiceButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_support_chat_rate_button"
        btn.setTitle("Avaliar Atendimento", for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Chat de Suporte"
        [chatPlaceholderLabel, messageField, sendMessageButton, rateServiceButton].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            chatPlaceholderLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            chatPlaceholderLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -60),

            messageField.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -8),
            messageField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            messageField.trailingAnchor.constraint(equalTo: sendMessageButton.leadingAnchor, constant: -8),
            messageField.heightAnchor.constraint(equalToConstant: 44),

            sendMessageButton.centerYAnchor.constraint(equalTo: messageField.centerYAnchor),
            sendMessageButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            rateServiceButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -60),
            rateServiceButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
        sendMessageButton.addTarget(self, action: #selector(sendTapped), for: .touchUpInside)
        rateServiceButton.addTarget(self, action: #selector(rateTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logViewSupport(channel: "chat")
        AnalyticsManager.shared.logScreenView(screenName: "Chat de Suporte", screenClass: "SupportChatViewController")
    }

    @objc private func sendTapped() {
        AnalyticsManager.shared.logEvent("support_message_sent")
    }

    @objc private func rateTapped() {
        AnalyticsManager.shared.logEvent("support_rating_tap")
    }
}

// MARK: - Edit Profile (Screen 41-42)

/// Allows the user to edit their personal account information.
class EditProfileViewController: UIViewController {

    private let fullNameField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_edit_profile_full_name_field"
        tf.accessibilityLabel = "Nome completo"
        tf.placeholder = "Nome completo"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let emailField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_edit_profile_email_field"
        tf.accessibilityLabel = "E-mail"
        tf.placeholder = "E-mail"
        tf.keyboardType = .emailAddress
        tf.autocapitalizationType = .none
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let phoneField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_edit_profile_phone_field"
        tf.accessibilityLabel = "Telefone"
        tf.placeholder = "Telefone"
        tf.keyboardType = .phonePad
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let birthDateField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_edit_profile_birth_date_field"
        tf.accessibilityLabel = "Data de nascimento"
        tf.placeholder = "Data de Nascimento"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let cpfField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_edit_profile_cpf_field"
        tf.accessibilityLabel = "CPF"
        tf.placeholder = "CPF"
        tf.keyboardType = .numberPad
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let saveButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_edit_profile_save_button"
        btn.setTitle("Salvar Alterações", for: .normal)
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
        title = "Edição de Perfil"
        let stack = UIStackView(arrangedSubviews: [fullNameField, emailField, phoneField, birthDateField, cpfField, saveButton])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            fullNameField.heightAnchor.constraint(equalToConstant: 50),
            emailField.heightAnchor.constraint(equalToConstant: 50),
            phoneField.heightAnchor.constraint(equalToConstant: 50),
            birthDateField.heightAnchor.constraint(equalToConstant: 50),
            cpfField.heightAnchor.constraint(equalToConstant: 50),
            saveButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Edição de Perfil", screenClass: "EditProfileViewController")
    }

    @objc private func saveTapped() {
        // Never log personal data — only the action.
        AnalyticsManager.shared.logEvent("profile_update_save")
        navigationController?.popViewController(animated: true)
    }
}
