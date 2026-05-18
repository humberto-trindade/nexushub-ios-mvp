/**
 * BookingHistoryViewController.swift
 *
 * Handles the post-booking travel screens (screens 29-32 of 42):
 *   - BookingHistoryViewController: list of active check-ins and reservations
 *   - DestinationsMapViewController: interactive destination exploration map
 *   - PhotoGalleryViewController: destination photo gallery
 *   - TravelReviewsViewController: user reviews and ratings for a destination
 */

import UIKit

// MARK: - Booking History / My Check-ins (Screen 29)

/// Displays the user's active and past hotel/flight bookings.
class BookingHistoryViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let bookings = [
        ("Hotel Ibis Paris", "Check-in: 15/08 · Check-out: 20/08", "hotel_ibis_aug"),
        ("Voo G3 1256 GRU→CDG", "Embarque: 14/08 às 22:40", "flight_g3_aug"),
        ("Hotel Mercure Roma", "Check-in: 22/09 · Check-out: 25/09", "hotel_mercure_sep"),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_booking_history_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "BookingCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let newBookingButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_booking_history_new_booking_button"
        btn.setTitle("Nova Reserva", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        btn.backgroundColor = .systemIndigo.withAlphaComponent(0.1)
        btn.setTitleColor(.systemIndigo, for: .normal)
        btn.layer.cornerRadius = 12
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Meus Check-ins"
        view.addSubview(tableView)
        view.addSubview(newBookingButton)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: newBookingButton.topAnchor, constant: -12),

            newBookingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            newBookingButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            newBookingButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            newBookingButton.heightAnchor.constraint(equalToConstant: 48),
        ])
        newBookingButton.addTarget(self, action: #selector(newBookingTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Meus Check-ins", screenClass: "BookingHistoryViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { bookings.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BookingCell", for: indexPath)
        let booking = bookings[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_booking_cell_\(booking.2)"
        cell.textLabel?.text = booking.0
        cell.detailTextLabel?.text = booking.1
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let booking = bookings[indexPath.row]
        AnalyticsManager.shared.logSelectContent(contentType: "booking", itemId: booking.2)
        let vc = DestinationsMapViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func newBookingTapped() {
        AnalyticsManager.shared.logEvent("new_booking_tap")
        let vc = TravelSearchViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - Destinations Map (Screen 30)

/// Displays an interactive map with popular travel destinations.
class DestinationsMapViewController: UIViewController {

    private let mapPlaceholderView: UIView = {
        let v = UIView()
        v.accessibilityIdentifier = "nexushub_destinations_map_view"
        v.accessibilityLabel = "Mapa de destinos de viagem"
        v.backgroundColor = .systemTeal.withAlphaComponent(0.15)
        v.layer.cornerRadius = 16
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let parisPin: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_map_pin_paris_button"
        btn.accessibilityLabel = "Pin de Paris no mapa"
        btn.setTitle("📍 Paris", for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let newYorkPin: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_map_pin_new_york_button"
        btn.accessibilityLabel = "Pin de Nova York no mapa"
        btn.setTitle("📍 Nova York", for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let tokyoPin: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_map_pin_tokyo_button"
        btn.accessibilityLabel = "Pin de Tóquio no mapa"
        btn.setTitle("📍 Tóquio", for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let viewPhotosButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_destinations_map_view_photos_button"
        btn.setTitle("Ver Fotos do Destino", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        btn.backgroundColor = .systemBlue.withAlphaComponent(0.1)
        btn.setTitleColor(.systemBlue, for: .normal)
        btn.layer.cornerRadius = 12
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Mapa de Destinos"
        [mapPlaceholderView, parisPin, newYorkPin, tokyoPin, viewPhotosButton].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            mapPlaceholderView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            mapPlaceholderView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mapPlaceholderView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            mapPlaceholderView.heightAnchor.constraint(equalToConstant: 300),

            parisPin.topAnchor.constraint(equalTo: mapPlaceholderView.topAnchor, constant: 60),
            parisPin.centerXAnchor.constraint(equalTo: mapPlaceholderView.centerXAnchor, constant: 30),

            newYorkPin.topAnchor.constraint(equalTo: mapPlaceholderView.topAnchor, constant: 100),
            newYorkPin.leadingAnchor.constraint(equalTo: mapPlaceholderView.leadingAnchor, constant: 20),

            tokyoPin.topAnchor.constraint(equalTo: mapPlaceholderView.topAnchor, constant: 140),
            tokyoPin.trailingAnchor.constraint(equalTo: mapPlaceholderView.trailingAnchor, constant: -20),

            viewPhotosButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            viewPhotosButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            viewPhotosButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            viewPhotosButton.heightAnchor.constraint(equalToConstant: 48),
        ])
        parisPin.addTarget(self, action: #selector(parisPinTapped), for: .touchUpInside)
        newYorkPin.addTarget(self, action: #selector(newYorkPinTapped), for: .touchUpInside)
        tokyoPin.addTarget(self, action: #selector(tokyoPinTapped), for: .touchUpInside)
        viewPhotosButton.addTarget(self, action: #selector(viewPhotosTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Mapa de Destinos", screenClass: "DestinationsMapViewController")
    }

    @objc private func parisPinTapped() {
        AnalyticsManager.shared.logSelectContent(contentType: "map_destination", itemId: "paris")
    }
    @objc private func newYorkPinTapped() {
        AnalyticsManager.shared.logSelectContent(contentType: "map_destination", itemId: "new_york")
    }
    @objc private func tokyoPinTapped() {
        AnalyticsManager.shared.logSelectContent(contentType: "map_destination", itemId: "tokyo")
    }
    @objc private func viewPhotosTapped() {
        AnalyticsManager.shared.logEvent("destination_photos_open")
        let vc = PhotoGalleryViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - Photo Gallery (Screen 31)

/// Displays a photo gallery for a selected travel destination.
class PhotoGalleryViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource {

    private let photoCount = 12

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let size = (UIScreen.main.bounds.width - 4) / 3
        layout.itemSize = CGSize(width: size, height: size)
        layout.minimumInteritemSpacing = 2
        layout.minimumLineSpacing = 2
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.accessibilityIdentifier = "nexushub_photo_gallery_collection_view"
        cv.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "PhotoCell")
        cv.delegate = self
        cv.dataSource = self
        cv.backgroundColor = .systemBackground
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    private let viewReviewsButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_photo_gallery_view_reviews_button"
        btn.setTitle("Ler Avaliações", for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Galeria de Fotos"
        view.addSubview(collectionView)
        view.addSubview(viewReviewsButton)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: viewReviewsButton.topAnchor, constant: -8),

            viewReviewsButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            viewReviewsButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
        viewReviewsButton.addTarget(self, action: #selector(viewReviewsTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Galeria de Fotos", screenClass: "PhotoGalleryViewController")
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { photoCount }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PhotoCell", for: indexPath)
        cell.accessibilityIdentifier = "nexushub_photo_cell_\(indexPath.item)"
        cell.backgroundColor = UIColor(hue: CGFloat(indexPath.item) / CGFloat(photoCount), saturation: 0.3, brightness: 0.9, alpha: 1)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        AnalyticsManager.shared.logEvent("photo_viewed", parameters: ["photo_index": indexPath.item])
    }

    @objc private func viewReviewsTapped() {
        AnalyticsManager.shared.logEvent("reviews_open_from_gallery")
        let vc = TravelReviewsViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - Travel Reviews (Screen 32)

/// Displays user-generated ratings and reviews for a travel destination.
class TravelReviewsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let reviews = [
        ("Carlos M.", "⭐⭐⭐⭐⭐", "Experiência incrível! A cidade é linda e a organização do voo foi perfeita."),
        ("Ana P.", "⭐⭐⭐⭐", "Ótima viagem. O hotel poderia melhorar o café da manhã."),
        ("Roberto T.", "⭐⭐⭐⭐⭐", "Recomendo muito. Usaria o NexusHub novamente com certeza!"),
        ("Juliana K.", "⭐⭐⭐", "Boa experiência geral, mas tive dificuldades com o check-in do voo."),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_travel_reviews_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "ReviewCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let writeReviewButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_travel_reviews_write_review_button"
        btn.setTitle("Escrever Avaliação", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        btn.backgroundColor = .systemYellow.withAlphaComponent(0.2)
        btn.setTitleColor(.systemOrange, for: .normal)
        btn.layer.cornerRadius = 12
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Reviews de Destino"
        view.addSubview(tableView)
        view.addSubview(writeReviewButton)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: writeReviewButton.topAnchor, constant: -12),

            writeReviewButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            writeReviewButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            writeReviewButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            writeReviewButton.heightAnchor.constraint(equalToConstant: 48),
        ])
        writeReviewButton.addTarget(self, action: #selector(writeReviewTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Reviews de Destino", screenClass: "TravelReviewsViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { reviews.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ReviewCell", for: indexPath)
        let review = reviews[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_review_cell_\(indexPath.row)"
        cell.textLabel?.text = "\(review.0) \(review.1)"
        cell.detailTextLabel?.text = review.2
        cell.detailTextLabel?.numberOfLines = 2
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        AnalyticsManager.shared.logEvent("review_expanded", parameters: ["review_index": indexPath.row])
    }

    @objc private func writeReviewTapped() {
        AnalyticsManager.shared.logEvent("write_review_tap", parameters: ["destination": "paris"])
        let vc = ProfileViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}
