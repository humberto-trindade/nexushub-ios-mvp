/**
 * AnalyticsManager.swift
 *
 * Centralized GA4/Firebase Analytics wrapper for the NexusHub iOS SuperApp.
 * Mirrors the AnalyticsManager in the Android/Web MVP for cross-platform parity.
 * All methods follow a strict no-PII policy: user identifiers must never be
 * passed as event parameters.
 */

import Foundation

/// Manages all GA4 analytics events and screen tracking for NexusHub.
final class AnalyticsManager {

    static let shared = AnalyticsManager()
    private init() {}

    // MARK: - Screen Tracking

    /// Logs a screen_view event with the given screen name and class.
    func logScreenView(screenName: String, screenClass: String) {
        print("[GA4] SCREEN_VIEW | name: '\(screenName)' | class: '\(screenClass)'")
        // Firebase.Analytics.logEvent(AnalyticsEventScreenView, parameters: [
        //     AnalyticsParameterScreenName: screenName,
        //     AnalyticsParameterScreenClass: screenClass
        // ])
    }

    // MARK: - Auth Events

    /// Logs a login event. Only the method is recorded; no credentials.
    func logLogin(method: String) {
        print("[GA4] EVENT | login | method: \(method)")
        // Analytics.logEvent(AnalyticsEventLogin, parameters: ["method": method])
    }

    /// Logs a sign_up event. Only the method is recorded; no PII.
    func logSignUp(method: String) {
        print("[GA4] EVENT | sign_up | method: \(method)")
        // Analytics.logEvent(AnalyticsEventSignUp, parameters: ["method": method])
    }

    // MARK: - Onboarding Events

    /// Logs progression through onboarding steps.
    func logOnboardingStep(step: Int, stepName: String) {
        print("[GA4] EVENT | onboarding_step | step: \(step) | name: \(stepName)")
    }

    /// Logs acceptance of terms and conditions.
    func logTermsAccepted() {
        print("[GA4] EVENT | terms_accepted")
    }

    // MARK: - E-Commerce Events

    /// Logs when a product is viewed.
    func logViewItem(itemId: String, itemName: String, itemCategory: String, price: Double) {
        print("[GA4] EVENT | view_item | id: \(itemId) | name: \(itemName) | category: \(itemCategory) | price: \(price)")
    }

    /// Logs when an item is added to the cart.
    func logAddToCart(itemId: String, itemName: String, price: Double, quantity: Int) {
        print("[GA4] EVENT | add_to_cart | id: \(itemId) | name: \(itemName) | price: \(price) | qty: \(quantity)")
    }

    /// Logs when a checkout step is reached.
    func logBeginCheckout(value: Double, currency: String = "BRL") {
        print("[GA4] EVENT | begin_checkout | value: \(value) | currency: \(currency)")
    }

    /// Logs when a purchase is completed.
    func logPurchase(transactionId: String, value: Double, currency: String = "BRL") {
        print("[GA4] EVENT | purchase | transaction_id: \(transactionId) | value: \(value) | currency: \(currency)")
    }

    /// Logs when a product list is viewed (e.g., category page).
    func logViewItemList(listId: String, listName: String) {
        print("[GA4] EVENT | view_item_list | list_id: \(listId) | list_name: \(listName)")
    }

    // MARK: - Travel / Booking Events

    /// Logs a flight or travel search.
    func logSearch(searchTerm: String, destination: String? = nil) {
        print("[GA4] EVENT | search | term: \(searchTerm) | destination: \(destination ?? "n/a")")
    }

    /// Logs when a flight or hotel is selected.
    func logSelectContent(contentType: String, itemId: String) {
        print("[GA4] EVENT | select_content | type: \(contentType) | id: \(itemId)")
    }

    /// Logs the start of a booking reservation flow.
    func logBeginBooking(bookingType: String, destination: String) {
        print("[GA4] EVENT | begin_booking | type: \(bookingType) | destination: \(destination)")
    }

    // MARK: - Profile Events

    /// Logs when the user views their order history.
    func logViewOrders() {
        print("[GA4] EVENT | view_orders")
    }

    /// Logs when the user navigates to a support screen.
    func logViewSupport(channel: String) {
        print("[GA4] EVENT | view_support | channel: \(channel)")
    }

    /// Logs when privacy settings or policy is viewed.
    func logViewPrivacyPolicy() {
        print("[GA4] EVENT | view_privacy_policy")
    }

    // MARK: - Generic

    /// Logs a generic named event with optional parameters.
    func logEvent(_ name: String, parameters: [String: Any] = [:]) {
        let paramsStr = parameters.map { "\($0.key)=\($0.value)" }.joined(separator: ", ")
        print("[GA4] EVENT | \(name) | \(paramsStr)")
    }
}
