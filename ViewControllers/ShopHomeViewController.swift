/**
 * ShopHomeViewController.swift
 *
 * Main entry point for the E-Commerce flow (screens 9-20 of 42).
 * Implements:
 *   - ShopHomeViewController: product grid home with categories banner
 *   - CategoryListViewController: list of top-level product categories
 *   - SubCategoryViewController: second-level category drill-down
 *
 * Uses UICollectionView for product grids and UITableView for category lists.
 * Fires view_item_list events to measure category engagement.
 */

import UIKit

// MARK: - Shop Home (Screen 9)

/// Displays the e-commerce home page with featured products and category shortcuts.
class ShopHomeViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource {

    private let categories = ["Moda", "Tecnologia", "Casa", "Esportes", "Livros"]
    private let featuredProducts = [
        ("Cadeira Gamer Pro", "R$ 1.299,90", "tech"),
        ("Tênis Running X3", "R$ 349,90", "sports"),
        ("Smart TV 55\"", "R$ 2.799,00", "tech"),
        ("Mochila Urban", "R$ 189,90", "fashion"),
    ]

    private lazy var categoryCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 90, height: 40)
        layout.minimumInteritemSpacing = 8
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.accessibilityIdentifier = "nexushub_shop_home_category_collection_view"
        cv.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "CategoryCell")
        cv.delegate = self
        cv.dataSource = self
        cv.backgroundColor = .systemBackground
        cv.showsHorizontalScrollIndicator = false
        cv.tag = 1
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    private lazy var productsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: (UIScreen.main.bounds.width - 48) / 2, height: 200)
        layout.minimumInteritemSpacing = 12
        layout.minimumLineSpacing = 12
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.accessibilityIdentifier = "nexushub_shop_home_products_collection_view"
        cv.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "ProductCell")
        cv.delegate = self
        cv.dataSource = self
        cv.backgroundColor = .systemGroupedBackground
        cv.tag = 2
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    private let searchButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_shop_home_search_button"
        btn.accessibilityLabel = "Buscar produtos"
        btn.setImage(UIImage(systemName: "magnifyingglass"), for: .normal)
        return btn
    }()

    private let cartButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_shop_home_cart_button"
        btn.accessibilityLabel = "Ver carrinho"
        btn.setImage(UIImage(systemName: "cart"), for: .normal)
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Home Loja"
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(customView: cartButton),
            UIBarButtonItem(customView: searchButton),
        ]
        view.addSubview(categoryCollectionView)
        view.addSubview(productsCollectionView)
        NSLayoutConstraint.activate([
            categoryCollectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            categoryCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categoryCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            categoryCollectionView.heightAnchor.constraint(equalToConstant: 44),

            productsCollectionView.topAnchor.constraint(equalTo: categoryCollectionView.bottomAnchor, constant: 12),
            productsCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            productsCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            productsCollectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])
        cartButton.addTarget(self, action: #selector(cartTapped), for: .touchUpInside)
        searchButton.addTarget(self, action: #selector(searchTapped), for: .touchUpInside)

        setupTabBar()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Home Loja", screenClass: "ShopHomeViewController")
        AnalyticsManager.shared.logViewItemList(listId: "shop_home_featured", listName: "Destaques")
    }

    private func setupTabBar() {
        let tabBar = UITabBar()
        tabBar.accessibilityIdentifier = "nexushub_main_tab_bar"
        let items = [
            UITabBarItem(title: "INÍCIO", image: UIImage(systemName: "arrow.clockwise"), tag: 0),
            UITabBarItem(title: "STORE", image: UIImage(systemName: "house"), tag: 1),
            UITabBarItem(title: "VIAGENS", image: UIImage(systemName: "airplane"), tag: 2),
            UITabBarItem(title: "PERFIL", image: UIImage(systemName: "person"), tag: 3),
        ]
        tabBar.items = items
        tabBar.selectedItem = items[1]
        tabBar.translatesAutoresizingMaskIntoConstraints = false
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return collectionView.tag == 1 ? categories.count : featuredProducts.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: collectionView.tag == 1 ? "CategoryCell" : "ProductCell", for: indexPath)
        if collectionView.tag == 1 {
            cell.accessibilityIdentifier = "nexushub_shop_category_cell_\(categories[indexPath.item].lowercased())"
        } else {
            cell.accessibilityIdentifier = "nexushub_shop_product_cell_\(featuredProducts[indexPath.item].2)"
        }
        cell.backgroundColor = collectionView.tag == 1 ? .systemBlue.withAlphaComponent(0.1) : .systemBackground
        cell.layer.cornerRadius = collectionView.tag == 1 ? 8 : 12
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView.tag == 1 {
            AnalyticsManager.shared.logViewItemList(listId: "category_\(categories[indexPath.item].lowercased())", listName: categories[indexPath.item])
            let vc = CategoryListViewController()
            navigationController?.pushViewController(vc, animated: true)
        } else {
            let product = featuredProducts[indexPath.item]
            AnalyticsManager.shared.logViewItem(itemId: product.2, itemName: product.0, itemCategory: "featured", price: 0)
            let vc = ProductDetailViewController()
            navigationController?.pushViewController(vc, animated: true)
        }
    }

    @objc private func cartTapped() {
        AnalyticsManager.shared.logEvent("cart_icon_tap", parameters: ["screen": "shop_home"])
        let vc = CartViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func searchTapped() {
        AnalyticsManager.shared.logSearch(searchTerm: "")
    }
}

// MARK: - Category List (Screen 10)

/// Displays the top-level product category list.
class CategoryListViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let categories = [
        ("Moda & Vestuário", "tshirt", "fashion"),
        ("Tecnologia & Games", "desktopcomputer", "tech"),
        ("Casa & Decoração", "house.fill", "home"),
        ("Esportes & Fitness", "figure.run", "sports"),
        ("Livros & Educação", "book.fill", "books"),
        ("Beleza & Saúde", "heart.fill", "health"),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_category_list_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "CategoryRow")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Categorias"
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
        AnalyticsManager.shared.logScreenView(screenName: "Categorias", screenClass: "CategoryListViewController")
        AnalyticsManager.shared.logViewItemList(listId: "all_categories", listName: "Todas as Categorias")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { categories.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryRow", for: indexPath)
        let cat = categories[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_category_row_\(cat.2)"
        cell.textLabel?.text = cat.0
        cell.imageView?.image = UIImage(systemName: cat.1)
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let cat = categories[indexPath.row]
        AnalyticsManager.shared.logViewItemList(listId: cat.2, listName: cat.0)
        let vc = SubCategoryViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - Sub-Category (Screen 11)

/// Displays second-level sub-categories and product list within a category.
class SubCategoryViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let subCategories = [
        ("Cadeiras Gamer", "gaming_chair"),
        ("Headsets e Fones", "headset"),
        ("Monitores", "monitor"),
        ("Teclados e Mouses", "keyboard"),
        ("Notebooks", "laptop"),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_subcategory_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "SubCatRow")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Sub-categorias"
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
        AnalyticsManager.shared.logScreenView(screenName: "Sub-categorias", screenClass: "SubCategoryViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { subCategories.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SubCatRow", for: indexPath)
        let sub = subCategories[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_subcategory_row_\(sub.1)"
        cell.textLabel?.text = sub.0
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let sub = subCategories[indexPath.row]
        AnalyticsManager.shared.logViewItemList(listId: sub.1, listName: sub.0)
        let vc = ProductDetailViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}
