/**
 * CartViewController.swift
 *
 * Handles the shopping cart and the full checkout funnel (screens 15-20 of 42):
 *   - CartViewController: cart item list with quantity controls
 *   - CheckoutViewController: address → payment → review steps
 *   - OrderConfirmationViewController: order success screen
 *   - OrderTrackingViewController: shipment tracking status
 *
 * Critical checkout events (begin_checkout, add_payment_info, purchase) are all fired here.
 */

import UIKit

// MARK: - Cart (Screen 15)

/// Displays the current cart contents and totals before checkout.
class CartViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let cartItems = [
        ("Cadeira Gamer Pro", "R$ 1.299,90", "cadeira_gamer_pro"),
        ("Headset 7.1 Surround", "R$ 249,90", "headset_71"),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_cart_items_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "CartItemCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let totalLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_cart_total_label"
        lbl.text = "Total: R$ 1.549,80"
        lbl.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let checkoutButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_cart_checkout_button"
        btn.setTitle("Finalizar Compra", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let couponField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_cart_coupon_field"
        tf.accessibilityLabel = "Código de cupom"
        tf.placeholder = "Cupom de desconto"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let applyCouponButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_cart_apply_coupon_button"
        btn.setTitle("Aplicar", for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Carrinho"
        view.addSubview(tableView)
        view.addSubview(couponField)
        view.addSubview(applyCouponButton)
        view.addSubview(totalLabel)
        view.addSubview(checkoutButton)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: couponField.topAnchor, constant: -8),

            couponField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            couponField.trailingAnchor.constraint(equalTo: applyCouponButton.leadingAnchor, constant: -8),
            couponField.bottomAnchor.constraint(equalTo: totalLabel.topAnchor, constant: -12),
            couponField.heightAnchor.constraint(equalToConstant: 44),

            applyCouponButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            applyCouponButton.centerYAnchor.constraint(equalTo: couponField.centerYAnchor),

            totalLabel.bottomAnchor.constraint(equalTo: checkoutButton.topAnchor, constant: -12),
            totalLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            checkoutButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            checkoutButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            checkoutButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            checkoutButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        checkoutButton.addTarget(self, action: #selector(checkoutTapped), for: .touchUpInside)
        applyCouponButton.addTarget(self, action: #selector(applyCouponTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Carrinho", screenClass: "CartViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { cartItems.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CartItemCell", for: indexPath)
        let item = cartItems[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_cart_item_\(item.2)"
        cell.textLabel?.text = item.0
        cell.detailTextLabel?.text = item.1
        return cell
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let removeAction = UIContextualAction(style: .destructive, title: "Remover") { [weak self] _, _, completion in
            self?.removeCartItem(at: indexPath)
            completion(true)
        }
        removeAction.accessibilityLabel = "Remover item do carrinho"
        return UISwipeActionsConfiguration(actions: [removeAction])
    }

    private func removeCartItem(at indexPath: IndexPath) {
        let item = cartItems[indexPath.row]
        AnalyticsManager.shared.logEvent("remove_from_cart", parameters: ["item_id": item.2, "item_name": item.0])
    }

    @objc private func checkoutTapped() {
        AnalyticsManager.shared.logBeginCheckout(value: 1549.80)
        let vc = CheckoutViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func applyCouponTapped() {
        AnalyticsManager.shared.logEvent("coupon_apply_attempt", parameters: ["screen": "cart"])
    }
}

// MARK: - Checkout (Screens 16-18)

/// Manages the multi-step checkout flow: address → payment → review.
class CheckoutViewController: UIViewController {

    private var currentStep: Int = 0
    private let steps = ["Endereço", "Pagamento", "Revisão"]

    private let stepIndicatorLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_checkout_step_label"
        lbl.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        lbl.textColor = .secondaryLabel
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    // Address fields
    private let streetField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_checkout_street_field"
        tf.accessibilityLabel = "Rua e número"
        tf.placeholder = "Rua e número"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let cityField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_checkout_city_field"
        tf.accessibilityLabel = "Cidade"
        tf.placeholder = "Cidade"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let zipCodeField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_checkout_zip_code_field"
        tf.accessibilityLabel = "CEP"
        tf.placeholder = "CEP"
        tf.keyboardType = .numberPad
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    // Payment fields
    private let cardNumberField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_checkout_card_number_field"
        tf.accessibilityLabel = "Número do cartão"
        tf.placeholder = "Número do Cartão"
        tf.keyboardType = .numberPad
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let cardNameField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_checkout_card_name_field"
        tf.accessibilityLabel = "Nome no cartão"
        tf.placeholder = "Nome no Cartão"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let cvvField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_checkout_cvv_field"
        tf.accessibilityLabel = "CVV"
        tf.placeholder = "CVV"
        tf.keyboardType = .numberPad
        tf.isSecureTextEntry = true
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let pixPaymentButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_checkout_pix_button"
        btn.setTitle("Pagar com PIX", for: .normal)
        btn.layer.borderWidth = 1.5
        btn.layer.borderColor = UIColor.systemGreen.cgColor
        btn.layer.cornerRadius = 12
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let continueButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_checkout_continue_button"
        btn.setTitle("Continuar", for: .normal)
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
        updateStepUI()
        [stepIndicatorLabel, streetField, cityField, zipCodeField,
         cardNumberField, cardNameField, cvvField, pixPaymentButton, continueButton]
            .forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            stepIndicatorLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stepIndicatorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            streetField.topAnchor.constraint(equalTo: stepIndicatorLabel.bottomAnchor, constant: 24),
            streetField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            streetField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            streetField.heightAnchor.constraint(equalToConstant: 48),

            cityField.topAnchor.constraint(equalTo: streetField.bottomAnchor, constant: 12),
            cityField.leadingAnchor.constraint(equalTo: streetField.leadingAnchor),
            cityField.trailingAnchor.constraint(equalTo: streetField.trailingAnchor),
            cityField.heightAnchor.constraint(equalToConstant: 48),

            zipCodeField.topAnchor.constraint(equalTo: cityField.bottomAnchor, constant: 12),
            zipCodeField.leadingAnchor.constraint(equalTo: streetField.leadingAnchor),
            zipCodeField.widthAnchor.constraint(equalToConstant: 150),
            zipCodeField.heightAnchor.constraint(equalToConstant: 48),

            cardNumberField.topAnchor.constraint(equalTo: zipCodeField.bottomAnchor, constant: 24),
            cardNumberField.leadingAnchor.constraint(equalTo: streetField.leadingAnchor),
            cardNumberField.trailingAnchor.constraint(equalTo: streetField.trailingAnchor),
            cardNumberField.heightAnchor.constraint(equalToConstant: 48),

            cardNameField.topAnchor.constraint(equalTo: cardNumberField.bottomAnchor, constant: 12),
            cardNameField.leadingAnchor.constraint(equalTo: streetField.leadingAnchor),
            cardNameField.trailingAnchor.constraint(equalTo: streetField.trailingAnchor),
            cardNameField.heightAnchor.constraint(equalToConstant: 48),

            cvvField.topAnchor.constraint(equalTo: cardNameField.bottomAnchor, constant: 12),
            cvvField.leadingAnchor.constraint(equalTo: streetField.leadingAnchor),
            cvvField.widthAnchor.constraint(equalToConstant: 120),
            cvvField.heightAnchor.constraint(equalToConstant: 48),

            pixPaymentButton.topAnchor.constraint(equalTo: cvvField.bottomAnchor, constant: 16),
            pixPaymentButton.leadingAnchor.constraint(equalTo: streetField.leadingAnchor),
            pixPaymentButton.trailingAnchor.constraint(equalTo: streetField.trailingAnchor),
            pixPaymentButton.heightAnchor.constraint(equalToConstant: 48),

            continueButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            continueButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            continueButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            continueButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        pixPaymentButton.addTarget(self, action: #selector(pixTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let name = "Checkout: \(steps[min(currentStep, steps.count - 1)])"
        AnalyticsManager.shared.logScreenView(screenName: name, screenClass: "CheckoutViewController")
    }

    private func updateStepUI() {
        let step = min(currentStep, steps.count - 1)
        title = "Checkout: \(steps[step])"
        stepIndicatorLabel.text = "Etapa \(step + 1) de \(steps.count): \(steps[step])"
    }

    @objc private func continueTapped() {
        currentStep += 1
        if currentStep >= steps.count {
            AnalyticsManager.shared.logPurchase(
                transactionId: "TXN-\(Int.random(in: 10000...99999))",
                value: 1549.80
            )
            let vc = OrderConfirmationViewController()
            navigationController?.pushViewController(vc, animated: true)
        } else {
            if currentStep == 1 {
                AnalyticsManager.shared.logEvent("add_shipping_info", parameters: ["step": "address_confirmed"])
            } else if currentStep == 2 {
                AnalyticsManager.shared.logEvent("add_payment_info", parameters: ["payment_type": "credit_card"])
            }
            updateStepUI()
        }
    }

    @objc private func pixTapped() {
        AnalyticsManager.shared.logEvent("add_payment_info", parameters: ["payment_type": "pix"])
    }
}

// MARK: - Order Confirmation (Screen 19)

/// Displays the order success screen with order number and next steps.
class OrderConfirmationViewController: UIViewController {

    private let checkmarkView: UIView = {
        let v = UIView()
        v.accessibilityIdentifier = "nexushub_order_confirmation_checkmark_view"
        v.backgroundColor = .systemGreen
        v.layer.cornerRadius = 40
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_order_confirmation_title_label"
        lbl.text = "Pedido Confirmado!"
        lbl.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let orderNumberLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_order_confirmation_order_number_label"
        lbl.text = "Pedido #NH-00123"
        lbl.font = UIFont.monospacedSystemFont(ofSize: 16, weight: .medium)
        lbl.textColor = .secondaryLabel
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let trackOrderButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_order_confirmation_track_button"
        btn.setTitle("Rastrear Pedido", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let continueShopping: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_order_confirmation_continue_shopping_button"
        btn.setTitle("Continuar Comprando", for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Confirmação de Pedido"
        navigationItem.hidesBackButton = true
        [checkmarkView, titleLabel, orderNumberLabel, trackOrderButton, continueShopping].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            checkmarkView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            checkmarkView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -100),
            checkmarkView.widthAnchor.constraint(equalToConstant: 80),
            checkmarkView.heightAnchor.constraint(equalToConstant: 80),

            titleLabel.topAnchor.constraint(equalTo: checkmarkView.bottomAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            orderNumberLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            orderNumberLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            trackOrderButton.bottomAnchor.constraint(equalTo: continueShopping.topAnchor, constant: -12),
            trackOrderButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            trackOrderButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            trackOrderButton.heightAnchor.constraint(equalToConstant: 54),

            continueShopping.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            continueShopping.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
        trackOrderButton.addTarget(self, action: #selector(trackTapped), for: .touchUpInside)
        continueShopping.addTarget(self, action: #selector(continueShoppingTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Confirmação de Pedido", screenClass: "OrderConfirmationViewController")
    }

    @objc private func trackTapped() {
        AnalyticsManager.shared.logEvent("order_tracking_tap", parameters: ["order_id": "NH-00123"])
        let vc = OrderTrackingViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func continueShoppingTapped() {
        AnalyticsManager.shared.logEvent("continue_shopping_tap")
        navigationController?.popToRootViewController(animated: true)
    }
}

// MARK: - Order Tracking (Screen 20)

/// Displays real-time shipment tracking status for an order.
class OrderTrackingViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let trackingSteps = [
        ("Pedido Confirmado", "checkmark.circle.fill", true),
        ("Em Separação", "shippingbox.fill", true),
        ("Em Transporte", "truck.box.fill", false),
        ("Saiu para Entrega", "bicycle", false),
        ("Entregue", "house.fill", false),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_order_tracking_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "TrackingStep")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let notifyMeButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_order_tracking_notify_button"
        btn.setTitle("Ativar Notificações de Entrega", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        btn.backgroundColor = .systemBlue.withAlphaComponent(0.1)
        btn.setTitleColor(.systemBlue, for: .normal)
        btn.layer.cornerRadius = 12
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Rastreamento"
        view.addSubview(tableView)
        view.addSubview(notifyMeButton)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: notifyMeButton.topAnchor, constant: -12),

            notifyMeButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            notifyMeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            notifyMeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            notifyMeButton.heightAnchor.constraint(equalToConstant: 48),
        ])
        notifyMeButton.addTarget(self, action: #selector(notifyTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Rastreamento", screenClass: "OrderTrackingViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { trackingSteps.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TrackingStep", for: indexPath)
        let step = trackingSteps[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_tracking_step_\(indexPath.row)"
        cell.textLabel?.text = step.0
        cell.imageView?.image = UIImage(systemName: step.1)
        cell.imageView?.tintColor = step.2 ? .systemGreen : .systemGray4
        cell.textLabel?.textColor = step.2 ? .label : .secondaryLabel
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        AnalyticsManager.shared.logEvent("tracking_step_tap", parameters: ["step_index": indexPath.row])
    }

    @objc private func notifyTapped() {
        AnalyticsManager.shared.logEvent("delivery_notification_opt_in", parameters: ["order_id": "NH-00123"])
    }
}
