# NexusHub iOS MVP

Versão iOS nativa (UIKit/Swift) do **NexusHub SuperApp MVP**, gerada como benchmark para testes do pipeline SAI Martech Flex.

## Propósito

Este app é o equivalente iOS do `nexushub-android-mvp` (React/TS). Ele cobre os mesmos **42 fluxos de tela** usando UIKit nativo com:

- `accessibilityIdentifier` semânticos em todos os elementos interativos
- Chamadas de analytics via `AnalyticsManager` (sem PII nos eventos)
- Campos PII (`email`, `password`, `cpf`, `phone`) com identificadores explícitos para teste de detecção
- Padrões UIKit reais: `UITableView`, `UICollectionView`, delegates, `UITextField`, `UIButton`

## Cobertura de Fluxos (42 telas)

| Fluxo | Telas | ViewControllers |
|---|---|---|
| **Onboarding & Auth** | 1-8 | SplashViewController, WelcomeViewController, LoginViewController, RegisterViewController, ForgotPasswordViewController, TermsViewController, InterestsViewController, SMSVerificationViewController |
| **E-Commerce** | 9-20 | ShopHomeViewController, CategoryListViewController, SubCategoryViewController, ProductDetailViewController, CartViewController, CheckoutViewController, OrderConfirmationViewController, OrderTrackingViewController |
| **Travel & Booking** | 21-32 | TravelSearchViewController, FlightResultsViewController, FlightDetailViewController, SeatSelectionViewController, HotelSearchViewController, HotelListViewController, HotelDetailViewController, RoomReservationViewController, BookingHistoryViewController, DestinationsMapViewController, PhotoGalleryViewController, TravelReviewsViewController |
| **Profile & Settings** | 33-42 | ProfileViewController, OrdersHistoryViewController, ChangePasswordViewController, NotificationsViewController, LanguageViewController, PrivacyPolicyViewController, FAQViewController, SupportChatViewController, EditProfileViewController |

## Estrutura de Arquivos

```
nexushub-ios-mvp/
├── Analytics/
│   └── AnalyticsManager.swift          # GA4 wrapper — no PII
├── ViewControllers/
│   ├── SplashViewController.swift      # Screens 1-2: Splash + Welcome
│   ├── LoginViewController.swift       # Screen 3: Login (email + password PII)
│   ├── RegisterViewController.swift    # Screens 4-5: Register + ForgotPassword (CPF + phone PII)
│   ├── OnboardingViewController.swift  # Screens 6-8: Terms + Interests + SMS OTP
│   ├── ShopHomeViewController.swift    # Screens 9-11: Shop Home + Categories + Sub-cats
│   ├── ProductDetailViewController.swift # Screens 12-14: Product Detail (3 variants)
│   ├── CartViewController.swift        # Screens 15-20: Cart + Checkout + Order
│   ├── TravelViewController.swift      # Screens 21-28: Flights + Seats + Hotels + Rooms
│   ├── BookingHistoryViewController.swift # Screens 29-32: Check-ins + Map + Gallery + Reviews
│   └── ProfileViewController.swift    # Screens 33-42: Profile + Settings + Support
└── README.md
```

## Analytics Events Cobertos

| Evento GA4 | Origem |
|---|---|
| `screen_view` | Todos os ViewControllers |
| `login` | LoginViewController |
| `sign_up` | RegisterViewController |
| `onboarding_step` | SplashViewController, InterestsViewController, SMSVerificationViewController |
| `terms_accepted` | TermsViewController |
| `view_item_list` | ShopHomeViewController, CategoryListViewController |
| `view_item` | ProductDetailViewController |
| `add_to_cart` | ProductDetailViewController, CartViewController |
| `begin_checkout` | CartViewController, ProductDetailViewController |
| `add_shipping_info` | CheckoutViewController |
| `add_payment_info` | CheckoutViewController |
| `purchase` | CheckoutViewController, RoomReservationViewController |
| `search` | TravelSearchViewController, HotelSearchViewController |
| `select_content` | FlightResultsViewController, HotelListViewController, ProfileViewController |
| `begin_booking` | HotelDetailViewController |
| `view_orders` | OrdersHistoryViewController |
| `view_support` | SupportChatViewController |
| `view_privacy_policy` | PrivacyPolicyViewController |

## Campos PII Detectáveis

| Campo | `accessibilityIdentifier` | Tela |
|---|---|---|
| E-mail login | `nexushub_login_email_field` | Login |
| Senha login | `nexushub_login_password_field` | Login |
| Nome completo | `nexushub_register_full_name_field` | Registro |
| E-mail registro | `nexushub_register_email_field` | Registro |
| CPF | `nexushub_register_cpf_field` | Registro |
| Telefone | `nexushub_register_phone_field` | Registro |
| Senha nova | `nexushub_register_password_field` | Registro |
| E-mail recuperação | `nexushub_forgot_password_email_phone_field` | Esqueci Senha |
| E-mail edição | `nexushub_edit_profile_email_field` | Editar Perfil |
| CPF edição | `nexushub_edit_profile_cpf_field` | Editar Perfil |
| Telefone edição | `nexushub_edit_profile_phone_field` | Editar Perfil |

## Uso no SAI Martech

Para analisar este app no SAI Martech Flex:

1. Suba para o GitHub ou use o modo Local
2. Selecione a plataforma **iOS (UIKit)**
3. O engine deve detectar:
   - ≥ 10 telas (`screen_view` events)
   - ≥ 50 elementos interativos
   - ≥ 10 campos PII
   - Cobertura dos eventos GA4 de e-commerce e travel
