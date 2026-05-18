/**
 * TravelViewController.swift
 *
 * Handles the full Travel & Booking flow (screens 21-32 of 42):
 *   - TravelSearchViewController: flight/destination search form
 *   - FlightResultsViewController: list of available flights
 *   - FlightDetailViewController: selected flight detail + seat info
 *   - SeatSelectionViewController: interactive seat map
 *   - HotelSearchViewController: hotel search at destination
 *   - HotelListViewController: filtered hotel results
 *   - HotelDetailViewController: hotel details + photos
 *   - RoomReservationViewController: room selection and booking confirmation
 *
 * Fires search, select_content, begin_booking, and purchase events throughout.
 */

import UIKit

// MARK: - Travel Search (Screen 21)

/// Displays the main travel search form for flights and hotels.
class TravelSearchViewController: UIViewController {

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_travel_search_title_label"
        lbl.text = "Para onde vamos?"
        lbl.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let originField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_travel_search_origin_field"
        tf.accessibilityLabel = "Cidade de origem"
        tf.placeholder = "Origem (ex: São Paulo - GRU)"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let destinationField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_travel_search_destination_field"
        tf.accessibilityLabel = "Cidade de destino"
        tf.placeholder = "Destino (ex: Paris - CDG)"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let departureDateField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_travel_search_departure_date_field"
        tf.accessibilityLabel = "Data de ida"
        tf.placeholder = "Data de ida"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let returnDateField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_travel_search_return_date_field"
        tf.accessibilityLabel = "Data de volta"
        tf.placeholder = "Data de volta (opcional)"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let passengersField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_travel_search_passengers_field"
        tf.accessibilityLabel = "Número de passageiros"
        tf.placeholder = "Passageiros (1)"
        tf.keyboardType = .numberPad
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let flightClassSegment: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Econômica", "Executiva", "Primeira Classe"])
        sc.accessibilityIdentifier = "nexushub_travel_search_class_selector"
        sc.selectedSegmentIndex = 0
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()

    private let searchFlightsButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_travel_search_flights_button"
        btn.setTitle("Buscar Voos", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemIndigo
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let popularDestinationsLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_travel_popular_destinations_label"
        lbl.text = "Destinos Populares"
        lbl.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let parisButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_travel_destination_paris_button"
        btn.setTitle("Paris", for: .normal)
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.separator.cgColor
        btn.layer.cornerRadius = 10
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let newYorkButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_travel_destination_new_york_button"
        btn.setTitle("Nova York", for: .normal)
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.separator.cgColor
        btn.layer.cornerRadius = 10
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let tokyoButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_travel_destination_tokyo_button"
        btn.setTitle("Tóquio", for: .normal)
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.separator.cgColor
        btn.layer.cornerRadius = 10
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Busca de Voos"
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        let destStack = UIStackView(arrangedSubviews: [parisButton, newYorkButton, tokyoButton])
        destStack.axis = .horizontal
        destStack.spacing = 10
        destStack.distribution = .fillEqually
        destStack.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [
            titleLabel, originField, destinationField, departureDateField,
            returnDateField, passengersField, flightClassSegment,
            searchFlightsButton, popularDestinationsLabel, destStack
        ])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            originField.heightAnchor.constraint(equalToConstant: 48),
            destinationField.heightAnchor.constraint(equalToConstant: 48),
            departureDateField.heightAnchor.constraint(equalToConstant: 48),
            returnDateField.heightAnchor.constraint(equalToConstant: 48),
            passengersField.heightAnchor.constraint(equalToConstant: 48),
            searchFlightsButton.heightAnchor.constraint(equalToConstant: 54),
            parisButton.heightAnchor.constraint(equalToConstant: 44),
        ])
        searchFlightsButton.addTarget(self, action: #selector(searchFlightsTapped), for: .touchUpInside)
        parisButton.addTarget(self, action: #selector(parisTapped), for: .touchUpInside)
        newYorkButton.addTarget(self, action: #selector(newYorkTapped), for: .touchUpInside)
        tokyoButton.addTarget(self, action: #selector(tokyoTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Busca de Voos", screenClass: "TravelSearchViewController")
    }

    @objc private func searchFlightsTapped() {
        AnalyticsManager.shared.logSearch(searchTerm: destinationField.text ?? "", destination: destinationField.text)
        let vc = FlightResultsViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func parisTapped() {
        destinationField.text = "Paris - CDG"
        AnalyticsManager.shared.logEvent("destination_shortcut_tap", parameters: ["destination": "paris"])
    }

    @objc private func newYorkTapped() {
        destinationField.text = "Nova York - JFK"
        AnalyticsManager.shared.logEvent("destination_shortcut_tap", parameters: ["destination": "new_york"])
    }

    @objc private func tokyoTapped() {
        destinationField.text = "Tóquio - NRT"
        AnalyticsManager.shared.logEvent("destination_shortcut_tap", parameters: ["destination": "tokyo"])
    }
}

// MARK: - Flight Results (Screen 22)

/// Lists available flights for the searched route.
class FlightResultsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let flights = [
        ("G3 1256", "GRU → CDG", "R$ 3.450,00", "14h30"),
        ("LA 8080", "GRU → CDG", "R$ 3.820,00", "17h10"),
        ("AA 945", "GRU → JFK", "R$ 4.100,00", "10h45"),
        ("AZ 680", "GRU → FCO", "R$ 3.200,00", "13h20"),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_flight_results_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "FlightCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let filterButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_flight_results_filter_button"
        btn.setTitle("Filtrar", for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Resultados de Voos"
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: filterButton)
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        filterButton.addTarget(self, action: #selector(filterTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Resultados de Voos", screenClass: "FlightResultsViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { flights.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FlightCell", for: indexPath)
        let flight = flights[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_flight_cell_\(flight.0.lowercased().replacingOccurrences(of: " ", with: "_"))"
        cell.textLabel?.text = "\(flight.0) — \(flight.1)"
        cell.detailTextLabel?.text = "\(flight.2) · \(flight.3)"
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let flight = flights[indexPath.row]
        AnalyticsManager.shared.logSelectContent(contentType: "flight", itemId: flight.0)
        let vc = FlightDetailViewController()
        vc.flightCode = flight.0
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func filterTapped() {
        AnalyticsManager.shared.logEvent("flight_results_filter_open")
    }
}

// MARK: - Flight Detail & Seat Selection (Screens 23-24)

/// Displays detailed flight information before seat selection.
class FlightDetailViewController: UIViewController {

    var flightCode: String = "G3 1256"

    private let flightCodeLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_flight_detail_code_label"
        lbl.font = UIFont.monospacedSystemFont(ofSize: 22, weight: .bold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let routeLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_flight_detail_route_label"
        lbl.text = "São Paulo (GRU) → Paris (CDG)"
        lbl.font = UIFont.systemFont(ofSize: 16)
        lbl.textColor = .secondaryLabel
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let priceLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_flight_detail_price_label"
        lbl.text = "R$ 3.450,00 / pessoa"
        lbl.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        lbl.textColor = .systemGreen
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let selectSeatsButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_flight_detail_select_seats_button"
        btn.setTitle("Escolher Assentos", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemIndigo
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let addLuggageButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_flight_detail_add_luggage_button"
        btn.setTitle("+ Adicionar Bagagem", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.separator.cgColor
        btn.layer.cornerRadius = 12
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Detalhe do Voo"
        flightCodeLabel.text = "Voo \(flightCode)"
        [flightCodeLabel, routeLabel, priceLabel, selectSeatsButton, addLuggageButton].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            flightCodeLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            flightCodeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),

            routeLabel.topAnchor.constraint(equalTo: flightCodeLabel.bottomAnchor, constant: 8),
            routeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),

            priceLabel.topAnchor.constraint(equalTo: routeLabel.bottomAnchor, constant: 24),
            priceLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),

            addLuggageButton.bottomAnchor.constraint(equalTo: selectSeatsButton.topAnchor, constant: -12),
            addLuggageButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            addLuggageButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            addLuggageButton.heightAnchor.constraint(equalToConstant: 48),

            selectSeatsButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            selectSeatsButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            selectSeatsButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            selectSeatsButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        selectSeatsButton.addTarget(self, action: #selector(selectSeatsTapped), for: .touchUpInside)
        addLuggageButton.addTarget(self, action: #selector(addLuggageTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Detalhe do Voo", screenClass: "FlightDetailViewController")
    }

    @objc private func selectSeatsTapped() {
        AnalyticsManager.shared.logEvent("flight_seat_selection_start", parameters: ["flight_code": flightCode])
        let vc = SeatSelectionViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func addLuggageTapped() {
        AnalyticsManager.shared.logEvent("add_luggage_tap", parameters: ["flight_code": flightCode])
    }
}

/// Interactive seat selection screen for the chosen flight.
class SeatSelectionViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource {

    private var selectedSeat: IndexPath?
    private let totalSeats = 30

    private lazy var seatCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 44, height: 44)
        layout.minimumInteritemSpacing = 6
        layout.minimumLineSpacing = 6
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.accessibilityIdentifier = "nexushub_seat_selection_collection_view"
        cv.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "SeatCell")
        cv.delegate = self
        cv.dataSource = self
        cv.backgroundColor = .systemBackground
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    private let confirmSeatButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_seat_selection_confirm_button"
        btn.setTitle("Confirmar Assento", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemIndigo
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Seleção de Assento"
        view.addSubview(seatCollectionView)
        view.addSubview(confirmSeatButton)
        NSLayoutConstraint.activate([
            seatCollectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            seatCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            seatCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            seatCollectionView.bottomAnchor.constraint(equalTo: confirmSeatButton.topAnchor, constant: -16),

            confirmSeatButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            confirmSeatButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            confirmSeatButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            confirmSeatButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        confirmSeatButton.addTarget(self, action: #selector(confirmSeatTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Seleção de Assento", screenClass: "SeatSelectionViewController")
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { totalSeats }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SeatCell", for: indexPath)
        cell.accessibilityIdentifier = "nexushub_seat_cell_\(indexPath.item)"
        cell.backgroundColor = selectedSeat == indexPath ? .systemIndigo : .systemGray5
        cell.layer.cornerRadius = 6
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedSeat = indexPath
        AnalyticsManager.shared.logEvent("seat_selected", parameters: ["seat_number": indexPath.item + 1])
        collectionView.reloadData()
    }

    @objc private func confirmSeatTapped() {
        guard let seat = selectedSeat else { return }
        AnalyticsManager.shared.logEvent("seat_confirmed", parameters: ["seat_number": seat.item + 1])
        let vc = HotelSearchViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - Hotel Search (Screen 25)

/// Handles the hotel search at a travel destination.
class HotelSearchViewController: UIViewController {

    private let destinationField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_hotel_search_destination_field"
        tf.accessibilityLabel = "Destino para hospedagem"
        tf.placeholder = "Destino (cidade)"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let checkInField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_hotel_search_check_in_field"
        tf.accessibilityLabel = "Data de check-in"
        tf.placeholder = "Check-in"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let checkOutField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_hotel_search_check_out_field"
        tf.accessibilityLabel = "Data de check-out"
        tf.placeholder = "Check-out"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let guestsField: UITextField = {
        let tf = UITextField()
        tf.accessibilityIdentifier = "nexushub_hotel_search_guests_field"
        tf.accessibilityLabel = "Número de hóspedes"
        tf.placeholder = "Hóspedes (2)"
        tf.keyboardType = .numberPad
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let searchHotelsButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_hotel_search_button"
        btn.setTitle("Procurar Hotéis", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemIndigo
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Busca de Hotéis"
        let stack = UIStackView(arrangedSubviews: [destinationField, checkInField, checkOutField, guestsField, searchHotelsButton])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            destinationField.heightAnchor.constraint(equalToConstant: 48),
            checkInField.heightAnchor.constraint(equalToConstant: 48),
            checkOutField.heightAnchor.constraint(equalToConstant: 48),
            guestsField.heightAnchor.constraint(equalToConstant: 48),
            searchHotelsButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        searchHotelsButton.addTarget(self, action: #selector(searchTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Busca de Hotéis", screenClass: "HotelSearchViewController")
    }

    @objc private func searchTapped() {
        AnalyticsManager.shared.logSearch(searchTerm: destinationField.text ?? "", destination: destinationField.text)
        let vc = HotelListViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - Hotel List (Screen 26)

/// Lists available hotels matching the search criteria.
class HotelListViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let hotels = [
        ("Hotel Ibis Paris", "⭐⭐⭐", "R$ 450/noite", "hotel_ibis"),
        ("Le Grand Hotel", "⭐⭐⭐⭐⭐", "R$ 1.200/noite", "le_grand"),
        ("Mercure Paris Centre", "⭐⭐⭐⭐", "R$ 780/noite", "mercure"),
        ("Novotel Paris Tour Eiffel", "⭐⭐⭐⭐", "R$ 950/noite", "novotel"),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_hotel_list_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "HotelCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Lista de Hotéis"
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
        AnalyticsManager.shared.logScreenView(screenName: "Lista de Hotéis", screenClass: "HotelListViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { hotels.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "HotelCell", for: indexPath)
        let hotel = hotels[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_hotel_cell_\(hotel.3)"
        cell.textLabel?.text = hotel.0
        cell.detailTextLabel?.text = "\(hotel.1) · \(hotel.2)"
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let hotel = hotels[indexPath.row]
        AnalyticsManager.shared.logSelectContent(contentType: "hotel", itemId: hotel.3)
        let vc = HotelDetailViewController()
        vc.hotelName = hotel.0
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - Hotel Detail & Room Reservation (Screens 27-28)

/// Displays full hotel detail: amenities, photos, and room options.
class HotelDetailViewController: UIViewController {

    var hotelName: String = "Hotel Ibis Paris"

    private let hotelNameLabel: UILabel = {
        let lbl = UILabel()
        lbl.accessibilityIdentifier = "nexushub_hotel_detail_name_label"
        lbl.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let reserveButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_hotel_detail_reserve_button"
        btn.setTitle("Reservar Quarto", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemIndigo
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let addToWishlistButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_hotel_detail_wishlist_button"
        btn.setTitle("Salvar nos Favoritos", for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Detalhe do Hotel"
        hotelNameLabel.text = hotelName
        [hotelNameLabel, reserveButton, addToWishlistButton].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            hotelNameLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            hotelNameLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            hotelNameLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            reserveButton.bottomAnchor.constraint(equalTo: addToWishlistButton.topAnchor, constant: -12),
            reserveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            reserveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            reserveButton.heightAnchor.constraint(equalToConstant: 54),

            addToWishlistButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            addToWishlistButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
        reserveButton.addTarget(self, action: #selector(reserveTapped), for: .touchUpInside)
        addToWishlistButton.addTarget(self, action: #selector(wishlistTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Detalhe do Hotel", screenClass: "HotelDetailViewController")
    }

    @objc private func reserveTapped() {
        AnalyticsManager.shared.logBeginBooking(bookingType: "hotel", destination: hotelName)
        let vc = RoomReservationViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func wishlistTapped() {
        AnalyticsManager.shared.logEvent("hotel_wishlist_add", parameters: ["hotel_name": hotelName])
    }
}

/// Displays room options and confirms the hotel reservation.
class RoomReservationViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let rooms = [
        ("Quarto Standard", "R$ 450/noite", "room_standard"),
        ("Quarto Superior", "R$ 620/noite", "room_superior"),
        ("Suíte Júnior", "R$ 980/noite", "room_suite_junior"),
        ("Suíte Executiva", "R$ 1.400/noite", "room_suite_exec"),
    ]

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.accessibilityIdentifier = "nexushub_room_reservation_table_view"
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "RoomCell")
        tv.delegate = self
        tv.dataSource = self
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let confirmReservationButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.accessibilityIdentifier = "nexushub_room_reservation_confirm_button"
        btn.setTitle("Confirmar Reserva", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.backgroundColor = .systemIndigo
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 14
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "Reserva de Quarto"
        view.addSubview(tableView)
        view.addSubview(confirmReservationButton)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: confirmReservationButton.topAnchor, constant: -12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            confirmReservationButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            confirmReservationButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            confirmReservationButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            confirmReservationButton.heightAnchor.constraint(equalToConstant: 54),
        ])
        confirmReservationButton.addTarget(self, action: #selector(confirmTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsManager.shared.logScreenView(screenName: "Reserva de Quarto", screenClass: "RoomReservationViewController")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { rooms.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "RoomCell", for: indexPath)
        let room = rooms[indexPath.row]
        cell.accessibilityIdentifier = "nexushub_room_cell_\(room.2)"
        cell.textLabel?.text = room.0
        cell.detailTextLabel?.text = room.1
        cell.accessoryType = .checkmark
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let room = rooms[indexPath.row]
        AnalyticsManager.shared.logEvent("room_selected", parameters: ["room_type": room.2])
    }

    @objc private func confirmTapped() {
        AnalyticsManager.shared.logPurchase(
            transactionId: "HBK-\(Int.random(in: 10000...99999))",
            value: 1350.00
        )
        let vc = BookingHistoryViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}
