/**
 * ProductDetailViewController.swift
 *
 * Handles the product detail screens (screens 12-14 of 42) with 3 product variants.
 * Fires view_item and add_to_cart events on user interaction.
 * Images are represented by placeholder views; real assets would be loaded via SDWebImage/Kingfisher.
 */

import UIKit

/// Displays detailed information for a product including images, price, variants, and reviews.
class ProductDetailViewController: UIViewController {

    var productId: String = "cadeira_gamer_pro"
    var productName: String = "Cadeira Gamer Pro"
    var productPrice: Double = 1299.90
    var productCategory: String = "tech"
    var variantIndex: Int = 1

    // MARK: - UI Elements

    private let productImageView: UIView = {
        let v = UIView()
        v.accessibilityIdentifier = "nexushub_product_detail_image_view"
        v.backgroundColor = .systemGray5
        v.layer.cornerRadius = 16
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let productNameLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_product_detail_name_label"
        lbl.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        lbl.numberOfLines = 2
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let productPriceLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_product_detail_price_label"
        lbl.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        lbl.textColor = .systemGreen
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let variantSegmentControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Variação 1", "Variação 2", "Variação 3"])
        sc.accessibilityIdentifier = "nexushub_product_detail_variant_selector"
        sc.selectedSegmentIndex = 0
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()

    private let quantityLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_product_detail_quantity_label"
        lbl.text = "Quantidade: 1"
        lbl.font = UIFont.systemFont(ofSize: 15)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let decreaseQuantityButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_product_detail_decrease_quantity_button"
        btn.accessibilityLabel = "Diminuir quantidade"
        btn.setTitle("−", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.separator.cgColor
        btn.layer.cornerRadius = 8
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let increaseQuantityButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_product_detail_increase_quantity_button"
        btn.accessibilityLabel = "Aumentar quantidade"
        btn.setTitle("+", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.separator.cgColor
        btn.layer.cornerRadius = 8
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let addToCartButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_product_detail_add_to_cart_button"
        btn.setTitle("Adicionar ao Carrinho", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let buyNowButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_product_detail_buy_now_button"
        btn.setTitle("Comprar Agora", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemOrange
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let wishlistButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_product_detail_wishlist_button"
        btn.accessibilityLabel = "Adicionar à lista de desejos"
        btn.setImage(UIImage(systemName: "heart"), for: .normal)
        return btn
    }()

    private var quantity: Int = 1

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Detalhes do Produto (Var \(variantIndex))"
        productNameLabel.text = productName
        productPriceLabel.text = String(format: "R$ %.2f", productPrice).replacingOccurrences(of: ".", with: ",")
        variantSegmentControl.selectedSegmentIndex = variantIndex - 1
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: wishlistButton)
        setupLayout()

        addToCartButton.addTarget(self, action: #selector(addToCartTapped), for: .touchUpInside)
        buyNowButton.addTarget(self, action: #selector(buyNowTapped), for: .touchUpInside)
        decreaseQuantityButton.addTarget(self, action: #selector(decreaseQuantity), for: .touchUpInside)
        increaseQuantityButton.addTarget(self, action: #selector(increaseQuantity), for: .touchUpInside)
        variantSegmentControl.addTarget(self, action: #selector(variantChanged), for: .valueChanged)
        wishlistButton.addTarget(self, action: #selector(wishlistTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(
            screenName: "Detalhes do Produto (Var \(variantIndex))",
            screenClass: "ProductDetailViewController"
        )
        AnalyticsManager.shared.logViewItem(
            itemId: productId,
            itemName: productName,
            itemCategory: productCategory,
            price: productPrice
        )
    }

    // MARK: - Layout

    private func setupLayout() {
        let quantityStack = UIStackView(arrangedSubviews: [decreaseQuantityButton, quantityLabel, increaseQuantityButton])
        quantityStack.axis = .horizontal
        quantityStack.spacing = 16
        quantityStack.translatesAutoresizingMaskIntoConstraints = false

        [productImageView, productNameLabel, productPriceLabel, variantSegmentControl,
         quantityStack, addToCartButton, buyNowButton].forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            productImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            productImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            productImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            productImageView.heightAnchor.constraint(equalToConstant: 220),

            productNameLabel.topAnchor.constraint(equalTo: productImageView.bottomAnchor, constant: 16),
            productNameLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            productNameLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            productPriceLabel.topAnchor.constraint(equalTo: productNameLabel.bottomAnchor, constant: 8),
            productPriceLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            variantSegmentControl.topAnchor.constraint(equalTo: productPriceLabel.bottomAnchor, constant: 16),
            variantSegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            variantSegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            quantityStack.topAnchor.constraint(equalTo: variantSegmentControl.bottomAnchor, constant: 20),
            quantityStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            addToCartButton.bottomAnchor.constraint(equalTo: buyNowButton.topAnchor, constant: -10),
            addToCartButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addToCartButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addToCartButton.heightAnchor.constraint(equalToConstant: 54),

            buyNowButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            buyNowButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            buyNowButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            buyNowButton.heightAnchor.constraint(equalToConstant: 54),

            decreaseQuantityButton.widthAnchor.constraint(equalToConstant: 40),
            decreaseQuantityButton.heightAnchor.constraint(equalToConstant: 40),
            increaseQuantityButton.widthAnchor.constraint(equalToConstant: 40),
            increaseQuantityButton.heightAnchor.constraint(equalToConstant: 40),
        ])
    }

    // MARK: - Actions

    @objc private func addToCartTapped() {
        AnalyticsManager.shared.logAddToCart(
            itemId: productId, itemName: productName,
            price: productPrice, quantity: quantity
        )
        let vc = CartViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func buyNowTapped() {
        AnalyticsManager.shared.logAddToCart(
            itemId: productId, itemName: productName,
            price: productPrice, quantity: quantity
        )
        AnalyticsManager.shared.logBeginCheckout(value: productPrice * Double(quantity))
        let vc = CheckoutViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func decreaseQuantity() {
        if quantity > 1 {
            quantity -= 1
            quantityLabel.text = "Quantidade: \(quantity)"
        }
    }

    @objc private func increaseQuantity() {
        quantity += 1
        quantityLabel.text = "Quantidade: \(quantity)"
        AnalyticsManager.shared.logEvent("quantity_change", parameters: ["product_id": productId, "quantity": quantity])
    }

    @objc private func variantChanged() {
        let selectedVariant = variantSegmentControl.selectedSegmentIndex + 1
        AnalyticsManager.shared.logEvent("variant_selected", parameters: ["product_id": productId, "variant": selectedVariant])
    }

    @objc private func wishlistTapped() {
        AnalyticsManager.shared.logEvent("add_to_wishlist", parameters: ["product_id": productId, "product_name": productName])
    }
}
