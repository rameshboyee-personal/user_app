class FaqItem {
  final String number;
  final String question;
  final String answer;
  const FaqItem({required this.number, required this.question, required this.answer});
}

class DocBlock {
  final bool isSubheading;
  final String text;
  const DocBlock({this.isSubheading = false, required this.text});
}

class DocSection {
  final String title;
  final List<DocBlock> blocks;
  const DocSection({required this.title, required this.blocks});
}

class SeawalaDocsData {
  static const String tagline = 'SeaWala — Fresh Seafood. Thoughtfully Sourced. Conveniently Delivered.';
  static const String effectiveDate = 'Effective Date: 26 October 2026';

  static const List<FaqItem> faqs = [
    FaqItem(number: '01', question: 'What is SeaWala?', answer: 'SeaWala is a seafood pre-booking platform that makes it convenient to order fish, prawns, and crabs for home delivery.'),
    FaqItem(number: '02', question: 'Which locations does SeaWala currently serve?', answer: 'We currently serve Hyderabad, subject to PIN code and delivery-area availability. We aim to expand our service to more locations in the future.'),
    FaqItem(number: '03', question: 'Which days does SeaWala deliver?', answer: 'SeaWala currently schedules home deliveries every Wednesday and Sunday.'),
    FaqItem(number: '04', question: 'Why does SeaWala follow a pre-booking model?', answer: 'At SeaWala, quality comes before quantity. Our pre-booking model helps us plan procurement, preparation, and packing according to customer demand, supporting better quality control and reducing unnecessary stock. Orders are scheduled for delivery on Wednesdays and Sundays rather than guaranteed same-day delivery.'),
    FaqItem(number: '05', question: 'How do I place an order?', answer: 'Choose your preferred seafood, select the quantity, add the items to your cart, enter your delivery address, select an available delivery date, and complete payment.'),
    FaqItem(number: '06', question: 'How can I check whether my location is serviceable?', answer: 'Enter your PIN code or select your delivery address on the map. The app will indicate whether SeaWala delivery is available at your location.'),
    FaqItem(number: '07', question: 'Where does SeaWala source its seafood?', answer: 'SeaWala aims to procure seafood through selected sourcing channels across Andhra Pradesh\'s coastal regions, along with freshwater fish sourced from relevant river-region supply channels, including the Godavari and Krishna regions. We focus on sourcing natural seafood rather than presenting hatchery-raised products as wild-caught. Product origin and sourcing methods may vary by species and availability.'),
    FaqItem(number: '08', question: 'What types of seafood are available?', answer: 'Our selection may include freshwater fish, marine fish, prawns, and crabs. Availability depends on the product, season, and sourcing conditions.'),
    FaqItem(number: '09', question: 'Is seafood cleaned and cut before delivery?', answer: 'Preparation options depend on the product. Where cleaning or cutting is available, the applicable preparation details will be mentioned on the product page.'),
    FaqItem(number: '10', question: 'How is my seafood packed?', answer: 'We use carefully selected, premium packaging designed to support hygienic handling and protect seafood during transportation.'),
    FaqItem(number: '11', question: 'How can I track my order?', answer: 'Open My Orders in the app, select your order, and view its latest status and delivery progress.'),
    FaqItem(number: '12', question: 'How will I know when my order is confirmed?', answer: 'After successfully placing your order and completing payment, you can view your order confirmation and details in the app.'),
    FaqItem(number: '13', question: 'What payment methods can I use?', answer: 'The payment methods supported by SeaWala will be displayed at checkout. Select your preferred available option to complete your order.'),
    FaqItem(number: '14', question: 'Can I cancel my order after placing it?', answer: 'Cancellation depends on your order status and SeaWala\'s cancellation policy. Please review the policy in the app or contact customer support for assistance.'),
    FaqItem(number: '15', question: 'Can I change my delivery address after placing an order?', answer: 'Address changes depend on the order status and delivery availability. Please contact customer support as soon as possible if you need to update your address.'),
    FaqItem(number: '16', question: 'What should I do if I receive the wrong product or have a quality concern?', answer: 'Please contact SeaWala customer support promptly with your order details and, if possible, photos of the issue. Our team will review your concern according to the applicable resolution policy.'),
    FaqItem(number: '17', question: 'What if an item becomes unavailable after I place my order?', answer: 'If an ordered item becomes unavailable, SeaWala will inform you and provide an appropriate resolution in accordance with its order and refund policy.'),
    FaqItem(number: '18', question: 'How do I contact SeaWala for help?', answer: 'Open the Customer Support section in the app to get assistance with orders, payments, deliveries, or product-related concerns.'),
    FaqItem(number: '19', question: 'Is seafood a good source of nutrition?', answer: 'Yes. Many seafood varieties provide high-quality protein and essential nutrients, including omega-3 fatty acids, vitamin B12, and minerals. Nutritional content varies by species and preparation.'),
    FaqItem(number: '20', question: 'How can I stay updated about new products and service areas?', answer: 'Check the SeaWala app for product availability, new offerings, delivery updates, and announcements about expanded service areas.'),
  ];

  static const List<DocSection> aboutSections = [
    DocSection(title: 'Bringing Nature’s Goodness to Your Table', blocks: [
      DocBlock(text: 'At SeaWala, we believe seafood is more than just food — it is a natural source of valuable nutrients that can be part of a balanced diet. Fish, prawns, and crabs provide high-quality protein and can supply important nutrients such as omega-3 fatty acids, vitamin B12, vitamin D, iodine, selenium, and other essential minerals, depending on the species.'),
      DocBlock(text: 'In today’s fast-paced lifestyle, making informed food choices matters. Our aim is to make nutritious seafood more accessible and convenient for families.'),
    ]),
    DocSection(title: 'Our Roots. Our Seafood.', blocks: [
      DocBlock(text: 'Inspired by the rich aquatic resources of Andhra Pradesh, SeaWala aims to source seafood from coastal regions and trusted procurement channels, including freshwater fish from the Godavari and Krishna river regions.'),
      DocBlock(text: 'From freshwater fish to marine fish, prawns, and crabs, we aim to offer a variety of seafood to suit different tastes and preferences.'),
    ]),
    DocSection(title: 'Our Commitment to Quality', blocks: [
      DocBlock(text: 'We believe good seafood begins with careful sourcing and responsible handling. We focus on appropriate handling, transportation, and hygienic packing to help maintain seafood quality from procurement to delivery.'),
      DocBlock(text: 'Our goal is to provide customers with a convenient and reliable way to pre-book seafood with confidence.'),
    ]),
    DocSection(title: 'Our Vision', blocks: [
      DocBlock(text: 'Our vision is to make quality seafood more accessible by simplifying the way people discover, pre-book, and receive their favourite fish, prawns, and crabs.'),
      DocBlock(text: 'We aim to build a trusted seafood brand rooted in quality, transparency, convenience, and a strong connection to the rich seafood resources of our coastal regions.'),
      DocBlock(text: 'Currently serving Hyderabad, SeaWala offers scheduled seafood deliveries every Wednesday and Sunday.'),
    ]),
    DocSection(title: 'A Note from Our Founder', blocks: [
      DocBlock(text: 'SeaWala was founded by Sai Surya Veeramalla with a vision to make seafood buying more convenient while connecting customers with the rich seafood resources of Andhra Pradesh’s coastal regions.'),
      DocBlock(text: 'We believe that good food, careful sourcing, and customer trust are essential to building a meaningful brand. Our journey is driven by the ambition to create a more convenient seafood experience for every customer we serve.'),
      DocBlock(text: 'Thank you for being part of the SeaWala journey and supporting our vision.'),
    ]),
  ];

  static const List<DocSection> privacySections = [
    DocSection(title: '1. Introduction', blocks: [
      DocBlock(isSubheading: false, text: 'Welcome to SeaWala.'),
      DocBlock(isSubheading: false, text: 'SeaWala aims to provide customers with a convenient way to pre-book fish, prawns, crabs, and other available seafood products through its mobile application and website.'),
      DocBlock(isSubheading: false, text: 'This Privacy Policy explains how SeaWala collects, uses, shares, stores, and protects personal information when customers use our services.'),
      DocBlock(isSubheading: false, text: 'We aim to handle personal information responsibly and in accordance with applicable Indian laws.'),
    ]),
    DocSection(title: '2. Information We Collect', blocks: [
      DocBlock(isSubheading: false, text: 'We collect personal information that is reasonably necessary to provide and improve our services. The information collected depends on the features you use.'),
      DocBlock(isSubheading: true, text: '2.1 Personal and Account Information'),
      DocBlock(isSubheading: false, text: 'This may include:'),
      DocBlock(isSubheading: false, text: 'Name'),
      DocBlock(isSubheading: false, text: 'Mobile number'),
      DocBlock(isSubheading: false, text: 'Email address, if provided'),
      DocBlock(isSubheading: false, text: 'Account and profile details'),
      DocBlock(isSubheading: true, text: '2.2 Delivery Address Information'),
      DocBlock(isSubheading: false, text: 'When you place an order, we may collect:'),
      DocBlock(isSubheading: false, text: 'House or flat number'),
      DocBlock(isSubheading: false, text: 'Street, locality, and area'),
      DocBlock(isSubheading: false, text: 'PIN code'),
      DocBlock(isSubheading: false, text: 'Landmark and delivery instructions'),
      DocBlock(isSubheading: false, text: 'Saved delivery addresses, if you choose to save them'),
      DocBlock(isSubheading: true, text: '2.3 Order Information'),
      DocBlock(isSubheading: false, text: 'This may include:'),
      DocBlock(isSubheading: false, text: 'Products ordered'),
      DocBlock(isSubheading: false, text: 'Product quantities and preparation preferences'),
      DocBlock(isSubheading: false, text: 'Order ID and order history'),
      DocBlock(isSubheading: false, text: 'Order confirmation and delivery status'),
      DocBlock(isSubheading: false, text: 'Cancellation, refund, and customer support records'),
      DocBlock(isSubheading: true, text: '2.4 Payment Information'),
      DocBlock(isSubheading: false, text: 'Payments may be processed through third-party payment service providers.'),
      DocBlock(isSubheading: false, text: 'SeaWala may receive information such as payment status, transaction reference, and payment confirmation needed to manage your order.'),
      DocBlock(isSubheading: false, text: 'We do not intend to collect or store confidential payment credentials such as UPI PINs, payment passwords, or full card security details on SeaWala\'s own systems.'),
      DocBlock(isSubheading: false, text: 'The exact payment information processed depends on the payment method and provider used.'),
      DocBlock(isSubheading: true, text: '2.5 Location Information'),
      DocBlock(isSubheading: false, text: 'If you grant location permission, SeaWala may use your device\'s location to help identify your delivery area, select an address, or check delivery serviceability.'),
      DocBlock(isSubheading: false, text: 'You may be able to enter your address manually if that feature is available.'),
      DocBlock(isSubheading: false, text: 'Location access will depend on the permissions you grant and the app\'s actual technical functionality. You can manage location permissions through your device settings.'),
      DocBlock(isSubheading: true, text: '2.6 Technical Information'),
      DocBlock(isSubheading: false, text: 'If collected by the app or website, technical information may include device type, operating system, app version, IP address, diagnostic information, and usage data needed for security, troubleshooting, and service improvement.'),
      DocBlock(isSubheading: false, text: 'We will not claim to collect particular technical information unless the relevant feature or service is actually used.'),
    ]),
    DocSection(title: '3. How We Use Your Information', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala may use personal information for the following purposes:'),
      DocBlock(isSubheading: false, text: 'Creating and managing customer accounts'),
      DocBlock(isSubheading: false, text: 'Verifying mobile numbers through OTPs'),
      DocBlock(isSubheading: false, text: 'Processing and confirming orders'),
      DocBlock(isSubheading: false, text: 'Planning seafood procurement, preparation, packing, and delivery'),
      DocBlock(isSubheading: false, text: 'Checking delivery address and serviceability'),
      DocBlock(isSubheading: false, text: 'Sending order confirmations and delivery updates'),
      DocBlock(isSubheading: false, text: 'Processing eligible cancellations and refunds'),
      DocBlock(isSubheading: false, text: 'Responding to customer questions and complaints'),
      DocBlock(isSubheading: false, text: 'Preventing fraud and protecting account security'),
      DocBlock(isSubheading: false, text: 'Improving app functionality and customer experience'),
      DocBlock(isSubheading: false, text: 'Meeting applicable legal and regulatory obligations'),
      DocBlock(isSubheading: false, text: 'We will process personal information for appropriate, specified purposes and in accordance with applicable law.'),
    ]),
    DocSection(title: '4. Consent and Your Choices', blocks: [
      DocBlock(isSubheading: false, text: 'Where consent is required, SeaWala will seek consent through an appropriate process and explain the purpose for which personal information is requested.'),
      DocBlock(isSubheading: false, text: 'You may choose whether to grant optional permissions, such as device location access. Refusing an optional permission may affect the related feature, such as automatic location detection.'),
      DocBlock(isSubheading: false, text: 'Where processing is based on consent, you may withdraw that consent through the available mechanism or by contacting us. Withdrawal does not affect the lawfulness of processing that took place before withdrawal.'),
      DocBlock(isSubheading: false, text: 'Certain information may still need to be retained or processed where permitted or required by law, including information necessary to complete transactions or address legal claims.'),
    ]),
    DocSection(title: '5. Location Permissions', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala may request access to your location when you use location-based features.'),
      DocBlock(isSubheading: false, text: 'Location information may be used to:'),
      DocBlock(isSubheading: false, text: 'Help identify your delivery area'),
      DocBlock(isSubheading: false, text: 'Assist with address selection'),
      DocBlock(isSubheading: false, text: 'Check PIN code and serviceability'),
      DocBlock(isSubheading: false, text: 'Support order delivery'),
      DocBlock(isSubheading: false, text: 'You can manage location permissions through your device settings or enter your address manually where supported.'),
      DocBlock(isSubheading: false, text: 'SeaWala will not claim to track your location continuously or in the background unless that functionality is actually implemented and appropriately disclosed.'),
    ]),
    DocSection(title: '6. Order Updates and Communications', blocks: [
      DocBlock(isSubheading: false, text: 'We may use your provided contact details to send communications relating to:'),
      DocBlock(isSubheading: false, text: 'OTP verification'),
      DocBlock(isSubheading: false, text: 'Account access'),
      DocBlock(isSubheading: false, text: 'Order confirmation'),
      DocBlock(isSubheading: false, text: 'Payment status'),
      DocBlock(isSubheading: false, text: 'Delivery updates'),
      DocBlock(isSubheading: false, text: 'Order changes or cancellations'),
      DocBlock(isSubheading: false, text: 'Refund status'),
      DocBlock(isSubheading: false, text: 'Customer support and complaints'),
      DocBlock(isSubheading: false, text: 'Important service or policy updates'),
      DocBlock(isSubheading: false, text: 'Promotional messages, where offered, will be handled in accordance with applicable law and any required consent or opt-out options.'),
    ]),
    DocSection(title: '7. When We Share Information', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala does not sell customers\' personal information as a business practice.'),
      DocBlock(isSubheading: false, text: 'We may share relevant information with service providers where reasonably necessary to operate our services, including'),
      DocBlock(isSubheading: false, text: 'Payment gateways and payment service providers'),
      DocBlock(isSubheading: false, text: 'Delivery personnel or logistics partners'),
      DocBlock(isSubheading: false, text: 'OTP, SMS, email, and notification providers'),
      DocBlock(isSubheading: false, text: 'Hosting and technical service providers'),
      DocBlock(isSubheading: false, text: 'Customer support and security service providers'),
      DocBlock(isSubheading: false, text: 'For example, a delivery partner may need your name, contact number, delivery address, and relevant order details to deliver your order.'),
      DocBlock(isSubheading: false, text: 'We may also disclose information when required by applicable law, a valid legal process, or a competent authority, or where necessary to protect legal rights and safety.'),
      DocBlock(isSubheading: false, text: 'We aim to limit shared information to what is necessary for the relevant purpose and expect service providers handling information on our behalf to apply appropriate safeguards.'),
    ]),
    DocSection(title: '8. Data Storage and Security', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala aims to use reasonable technical and organisational safeguards to protect personal information against unauthorised access, disclosure, alteration, loss, or misuse.'),
      DocBlock(isSubheading: false, text: 'The safeguards used will depend on the systems and service providers supporting the app and website.'),
      DocBlock(isSubheading: false, text: 'No digital system can guarantee absolute security. Customers should keep their account credentials private and never share OTPs or confidential payment credentials.'),
      DocBlock(isSubheading: false, text: 'If a personal data breach occurs, SeaWala will take appropriate steps in accordance with applicable legal requirements.'),
    ]),
    DocSection(title: '9. Data Retention and Deletion', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala will retain personal information only for as long as reasonably necessary for the purposes described in this policy or for the period required by applicable law.'),
      DocBlock(isSubheading: false, text: 'For example, certain order, transaction, accounting, or complaint records may need to be retained for legal, regulatory, or dispute-resolution purposes.'),
      DocBlock(isSubheading: false, text: 'When personal information is no longer required, we will take appropriate steps to delete or anonymise it, subject to applicable legal obligations.'),
      DocBlock(isSubheading: false, text: 'You may contact us to request deletion of personal information associated with your account. We may need to verify your identity before processing the request. Some information may need to be retained where legally required or otherwise permitted by law.'),
    ]),
    DocSection(title: '10. Your Privacy Rights', blocks: [
      DocBlock(isSubheading: false, text: 'Subject to applicable law, you may have the right to:'),
      DocBlock(isSubheading: false, text: 'Request information about the personal data associated with you'),
      DocBlock(isSubheading: false, text: 'Request correction of inaccurate or incomplete information'),
      DocBlock(isSubheading: false, text: 'Request deletion of personal information where applicable'),
      DocBlock(isSubheading: false, text: 'Withdraw consent where processing relies on consent'),
      DocBlock(isSubheading: false, text: 'Raise a privacy-related complaint'),
      DocBlock(isSubheading: false, text: 'Exercise other rights available under applicable data-protection law'),
      DocBlock(isSubheading: false, text: 'To submit a request, contact us using the details in the Contact Us section.'),
      DocBlock(isSubheading: false, text: 'We may ask for reasonable information to verify your identity and understand your request. We will respond in accordance with applicable legal requirements.'),
    ]),
    DocSection(title: '11. Children\'s Privacy', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala is intended for customers who are legally eligible to place orders under applicable law.'),
      DocBlock(isSubheading: false, text: 'We do not knowingly seek to collect personal information from children in violation of applicable legal requirements. Where special protections or consent requirements apply to children, we will handle personal information in accordance with those requirements.'),
      DocBlock(isSubheading: false, text: 'If you believe that personal information has been collected from a child inappropriately, please contact us so that we can review the concern and take appropriate action.'),
    ]),
    DocSection(title: '12. Cookies and Similar Technologies', blocks: [
      DocBlock(isSubheading: false, text: 'If our website uses cookies or similar technologies, they may be used to support essential website functions, maintain security, understand website performance, or improve the user experience.'),
      DocBlock(isSubheading: false, text: 'Where required, appropriate information and consent or preference controls will be provided.'),
      DocBlock(isSubheading: false, text: 'The technologies used on the website may differ from those used in the mobile application.'),
    ]),
    DocSection(title: '13. Third-Party Services', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala may rely on third-party services for payment processing, maps, OTP verification, notifications, hosting, or other platform functions.'),
      DocBlock(isSubheading: false, text: 'When you use those services, the relevant provider may process information under its own privacy policy and terms.'),
      DocBlock(isSubheading: false, text: 'SeaWala will take reasonable steps to manage information shared with service providers, subject to applicable law. Third-party services may also have their own terms and privacy practices.'),
    ]),
    DocSection(title: '14. Changes to This Privacy Policy', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala may update this Privacy Policy to reflect changes in our services, technology, information-handling practices, or legal requirements.'),
      DocBlock(isSubheading: false, text: 'The latest version will be published on the SeaWala app or website with an updated effective date. Where required by law, we will provide appropriate notice or seek consent for relevant changes.'),
      DocBlock(isSubheading: false, text: 'Customers are encouraged to review this policy periodically.'),
    ]),
    DocSection(title: '15. Contact Us', blocks: [
      DocBlock(isSubheading: false, text: 'For questions about this Privacy Policy, personal information, or privacy-related requests, you can contact SeaWala:'),
      DocBlock(isSubheading: false, text: 'Email: seawala2026@gmail.com\nPhone: 81799 25989'),
      DocBlock(isSubheading: false, text: 'Please describe your request clearly and include relevant account or order information where necessary. Do not send passwords, OTPs, UPI PINs, or other confidential payment credentials.'),
      DocBlock(isSubheading: false, text: 'For customer grievances, you may also contact:'),
      DocBlock(isSubheading: false, text: 'Grievance Officer: Mandapati Anand\nEmail: seawala2026@gmail.com\nPhone: 81799 25989'),
      DocBlock(isSubheading: false, text: 'We will review and address requests in accordance with applicable law.'),
    ]),
  ];

  static const List<DocSection> termsSections = [
    DocSection(title: '1. Introduction', blocks: [
      DocBlock(isSubheading: false, text: 'Welcome to SeaWala. These Terms & Conditions govern your use of the SeaWala mobile application, website, and related services.'),
      DocBlock(isSubheading: false, text: 'SeaWala aims to provide a convenient seafood pre-booking experience, allowing customers to browse and order available fish, prawns, crabs, and other seafood products for scheduled delivery.'),
      DocBlock(isSubheading: false, text: 'By accessing or using our platform, you agree to these Terms & Conditions. If you do not agree with these terms, please discontinue using the platform.'),
    ]),
    DocSection(title: '2. About SeaWala', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala aims to provide a convenient seafood pre-booking and delivery service, initially focused on Hyderabad, subject to serviceability and applicable operational requirements.'),
      DocBlock(isSubheading: false, text: 'Our objective is to make seafood ordering more convenient through planned procurement, preparation, packing, and scheduled delivery.'),
      DocBlock(isSubheading: false, text: 'Brand: SeaWala\nCustomer Support Email: seawala2026@gmail.com\nCustomer Support Phone: 81799 25989'),
    ]),
    DocSection(title: '3. Eligibility and Account Registration', blocks: [
      DocBlock(isSubheading: false, text: 'Customers must provide accurate information when registering or placing an order.'),
      DocBlock(isSubheading: false, text: 'Customers are responsible for keeping their account credentials and OTPs secure. Please do not share confidential login or payment information with anyone.'),
      DocBlock(isSubheading: false, text: 'SeaWala may restrict access to accounts involved in fraudulent activity, misuse of the platform, or violations of these Terms, subject to applicable law.'),
    ]),
    DocSection(title: '4. Service Area', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala initially intends to serve customers in Hyderabad. Service availability will depend on the delivery PIN code, address, and operational coverage displayed on the platform.'),
      DocBlock(isSubheading: false, text: 'Customers should verify their address before placing an order. Availability in other cities or locations is not guaranteed unless SeaWala announces that service has been launched there.'),
    ]),
    DocSection(title: '5. Pre-Booking and Delivery Schedule', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala follows a planned pre-booking model to help organise seafood procurement and preparation according to customer demand.'),
      DocBlock(isSubheading: false, text: 'The planned delivery days are Wednesday and Sunday, subject to availability and confirmation at checkout.'),
      DocBlock(isSubheading: false, text: 'Customers should select an available delivery date when ordering.'),
      DocBlock(isSubheading: false, text: 'Same-day delivery is not guaranteed.'),
      DocBlock(isSubheading: false, text: 'Orders are subject to product availability and serviceability.'),
      DocBlock(isSubheading: false, text: 'Delivery schedules may change due to weather, transportation, supply, or other operational circumstances.'),
      DocBlock(isSubheading: false, text: 'Any significant change affecting a confirmed order will be communicated where reasonably possible.'),
    ]),
    DocSection(title: '6. Products and Availability', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala may offer freshwater fish, marine fish, prawns, crabs, and other seafood products depending on availability.'),
      DocBlock(isSubheading: false, text: 'Product descriptions, photographs, prices, weights, and preparation options will be displayed on the platform where applicable.'),
      DocBlock(isSubheading: false, text: 'As seafood is a natural product, actual size, colour, appearance, and texture may vary. Photographs are illustrative and may not represent the exact size or appearance of every item.'),
      DocBlock(isSubheading: false, text: 'If a product becomes unavailable after an order is placed, SeaWala will inform the customer and explain the available options. A different product will not be substituted without the customer\'s consent.'),
    ]),
    DocSection(title: '7. Sourcing and Quality', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala aims to procure seafood through suitable supply channels, including coastal regions of Andhra Pradesh and freshwater fish supply channels associated with the Godavari and Krishna river regions, where applicable.'),
      DocBlock(isSubheading: false, text: 'The origin and sourcing method may vary by product and availability. Specific claims such as wild-caught, river-caught, or farm-raised will be made only where they can be substantiated.'),
      DocBlock(isSubheading: false, text: 'SeaWala aims to follow appropriate food-safety, handling, transportation, and packing practices, subject to applicable requirements.'),
    ]),
    DocSection(title: '8. Cleaning, Cutting and Product Weight', blocks: [
      DocBlock(isSubheading: false, text: 'Where cleaning, cutting, peeling, or other preparation options are available, customers should review the selected option and applicable price before confirming their order.'),
      DocBlock(isSubheading: false, text: 'The listed price should specify whether it applies to whole seafood or a cleaned/cut product, as applicable.'),
      DocBlock(isSubheading: false, text: 'Cleaning and cutting may affect the final usable weight. Relevant weight information, expected variations, and additional preparation charges should be disclosed before order confirmation.'),
    ]),
    DocSection(title: '9. Prices, Fees and Taxes', blocks: [
      DocBlock(isSubheading: false, text: 'All prices will be displayed in Indian Rupees (INR).'),
      DocBlock(isSubheading: false, text: 'Depending on the order, the total payable amount may include:'),
      DocBlock(isSubheading: false, text: 'Seafood product price'),
      DocBlock(isSubheading: false, text: 'Platform or service fee'),
      DocBlock(isSubheading: false, text: 'Packaging and handling charges'),
      DocBlock(isSubheading: false, text: 'Delivery charges'),
      DocBlock(isSubheading: false, text: 'Applicable taxes'),
      DocBlock(isSubheading: false, text: 'Applicable charges and taxes will be shown before the customer completes checkout. No undisclosed fee should be added to a confirmed order.'),
      DocBlock(isSubheading: false, text: 'Prices and product availability may change from time to time. Changes will not retrospectively alter confirmed orders except where permitted by applicable law and properly communicated.'),
    ]),
    DocSection(title: '10. Order Placement and Confirmation', blocks: [
      DocBlock(isSubheading: false, text: 'Customers may place orders by selecting products, choosing quantities and available preparation options, entering a serviceable delivery address, selecting an available delivery date, and completing checkout.'),
      DocBlock(isSubheading: false, text: 'An order will be treated as confirmed when SeaWala communicates confirmation through the app, website, or another designated channel.'),
      DocBlock(isSubheading: false, text: 'If an order cannot be fulfilled after payment, SeaWala will inform the customer and arrange an appropriate resolution, including a refund where applicable.'),
      DocBlock(isSubheading: false, text: 'Customers should review their product selection, quantity, delivery address, and total payable amount before confirming an order.'),
    ]),
    DocSection(title: '11. Payments', blocks: [
      DocBlock(isSubheading: false, text: 'Customers may use the payment methods made available at checkout.'),
      DocBlock(isSubheading: false, text: 'If payment fails, is duplicated, remains pending, or is deducted without a confirmed order, customers should contact SeaWala using the support details provided below.'),
      DocBlock(isSubheading: false, text: 'SeaWala will review payment concerns and coordinate an appropriate resolution in accordance with applicable payment rules and law.'),
      DocBlock(isSubheading: false, text: 'Customers should never share their OTP, password, or confidential payment credentials with anyone claiming to represent SeaWala.'),
    ]),
    DocSection(title: '12. Order Cancellation and Modification', blocks: [
      DocBlock(isSubheading: false, text: 'Cancellation and modification requests may depend on the order status and whether procurement, preparation, packing, or dispatch has begun.'),
      DocBlock(isSubheading: false, text: 'Customers should contact SeaWala as early as possible to request cancellation or changes to an order.'),
      DocBlock(isSubheading: false, text: 'Any cancellation restrictions, applicable charges, and refund conditions must be communicated clearly and handled in accordance with applicable law.'),
      DocBlock(isSubheading: false, text: 'Changes to product selection, quantity, delivery date, or address are subject to availability and operational feasibility.'),
      DocBlock(isSubheading: false, text: 'Nothing in this section limits any cancellation or refund rights that customers have under applicable law.'),
    ]),
    DocSection(title: '13. Refunds', blocks: [
      DocBlock(isSubheading: false, text: 'Refunds may be applicable when:'),
      DocBlock(isSubheading: false, text: 'A confirmed order cannot be fulfilled by SeaWala.'),
      DocBlock(isSubheading: false, text: 'An eligible order is cancelled.'),
      DocBlock(isSubheading: false, text: 'Payment is deducted but the order is not confirmed.'),
      DocBlock(isSubheading: false, text: 'A duplicate payment or verified payment error occurs.'),
      DocBlock(isSubheading: false, text: 'A product complaint warrants a refund.'),
      DocBlock(isSubheading: false, text: 'A refund is otherwise required under applicable law.'),
      DocBlock(isSubheading: false, text: 'Approved refunds will generally be processed to the original payment method where feasible. The time taken for the amount to appear in the customer\'s account may depend on the payment provider or bank.'),
      DocBlock(isSubheading: false, text: 'SeaWala will communicate the status and applicable processing timeline where available. Refunds will be handled in accordance with the applicable policy and law.'),
    ]),
    DocSection(title: '14. Delivery and Receipt', blocks: [
      DocBlock(isSubheading: false, text: 'Customers must provide a complete delivery address, accurate contact details, and any necessary directions.'),
      DocBlock(isSubheading: false, text: 'Customers should be available to receive their order on the selected delivery date.'),
      DocBlock(isSubheading: false, text: 'Delivery may be delayed due to weather, traffic, transport disruptions, supply issues, or other unforeseen circumstances. SeaWala will make reasonable efforts to communicate material delays.'),
      DocBlock(isSubheading: false, text: 'If delivery cannot be completed because of an incorrect address or the customer\'s unavailability, SeaWala will contact the customer where reasonably possible to determine the next steps. Any additional charges or restrictions must be disclosed and applied in accordance with applicable law.'),
    ]),
    DocSection(title: '15. Product Complaints', blocks: [
      DocBlock(isSubheading: false, text: 'If a customer receives an incorrect, damaged, missing, or potentially unsuitable product, they should contact SeaWala as soon as reasonably possible.'),
      DocBlock(isSubheading: false, text: 'Customers may be asked to provide their order ID, a description of the issue, and relevant photographs where appropriate.'),
      DocBlock(isSubheading: false, text: 'SeaWala will review the complaint and determine an appropriate resolution based on the circumstances, the applicable policy, and legal requirements. Depending on the case, the resolution may include a replacement, refund, or another suitable remedy.'),
      DocBlock(isSubheading: false, text: 'These terms do not restrict a customer\'s statutory rights.'),
    ]),
    DocSection(title: '16. Food Safety and Customer Responsibilities', blocks: [
      DocBlock(isSubheading: false, text: 'Seafood is perishable and requires appropriate handling and storage after delivery.'),
      DocBlock(isSubheading: false, text: 'Customers should follow suitable storage and preparation practices and should not consume seafood that appears spoiled or unsafe.'),
      DocBlock(isSubheading: false, text: 'Customers should promptly inform SeaWala of any product-quality or food-safety concern.'),
      DocBlock(isSubheading: false, text: 'SeaWala will handle such complaints in accordance with applicable food-safety and consumer-protection requirements.'),
    ]),
    DocSection(title: '17. Offers and Promotions', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala may offer discounts, promotional codes, referral benefits, or other offers from time to time.'),
      DocBlock(isSubheading: false, text: 'Each offer may have its own eligibility criteria, validity period, and usage conditions. These will be communicated with the relevant promotion.'),
      DocBlock(isSubheading: false, text: 'Offers may not be combined unless expressly permitted. Changes to promotions will be handled in accordance with the stated conditions and applicable law.'),
    ]),
    DocSection(title: '18. Acceptable Use', blocks: [
      DocBlock(isSubheading: false, text: 'Customers must not use the SeaWala platform for fraudulent or unlawful activities, impersonate another person, attempt unauthorised access to the platform, or interfere with its security and operation.'),
      DocBlock(isSubheading: false, text: 'SeaWala may take reasonable steps to address misuse, including restricting access where appropriate and permitted by law.'),
    ]),
    DocSection(title: '19. Third-Party Services', blocks: [
      DocBlock(isSubheading: false, text: 'The platform may use third-party services for payment processing, OTP verification, maps, notifications, or other operational functions.'),
      DocBlock(isSubheading: false, text: 'The availability of these services may be affected by circumstances outside SeaWala\'s control. Any applicable third-party terms may also apply.'),
    ]),
    DocSection(title: '20. Service Interruptions', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala\'s operations may be affected by severe weather, transportation disruptions, supply shortages, technical issues, government restrictions, or other circumstances beyond reasonable control.'),
      DocBlock(isSubheading: false, text: 'Where such circumstances affect a confirmed order, SeaWala will make reasonable efforts to inform the customer and provide an appropriate resolution in accordance with applicable law.'),
    ]),
    DocSection(title: '21. Changes to These Terms', blocks: [
      DocBlock(isSubheading: false, text: 'SeaWala may update these Terms & Conditions to reflect changes in its services, operations, or legal requirements.'),
      DocBlock(isSubheading: false, text: 'The revised version will be published on the app or website with an updated effective date. Customers are encouraged to review the terms periodically.'),
    ]),
    DocSection(title: '22. Grievance Redressal', blocks: [
      DocBlock(isSubheading: false, text: 'Customers may contact SeaWala for complaints regarding orders, payments, delivery, product quality, or other service-related matters.'),
      DocBlock(isSubheading: false, text: 'Grievance Officer'),
      DocBlock(isSubheading: false, text: 'Name: Mandapati Anand'),
      DocBlock(isSubheading: false, text: 'Designation: Grievance Officer'),
      DocBlock(isSubheading: false, text: 'Email: seawala2026@gmail.com'),
      DocBlock(isSubheading: false, text: 'Phone: 81799 25989'),
      DocBlock(isSubheading: false, text: 'Customers should provide their name, contact details, order ID where applicable, and a clear description of their complaint.'),
      DocBlock(isSubheading: false, text: 'Complaints will be acknowledged within 48 hours and addressed within the applicable legally prescribed period, including the one-month redressal period where required under the Consumer Protection (E-Commerce) Rules, 2020.'),
      DocBlock(isSubheading: false, text: 'Customers may use the email address or phone number above to follow up on an existing complaint.'),
    ]),
    DocSection(title: '23. Applicable Law and Consumer Rights', blocks: [
      DocBlock(isSubheading: false, text: 'These Terms & Conditions are governed by the laws of India.'),
      DocBlock(isSubheading: false, text: 'Disputes will be handled by the appropriate authorities or courts having jurisdiction under applicable law.'),
      DocBlock(isSubheading: false, text: 'Nothing in these terms is intended to waive or restrict any statutory rights available to customers under applicable Indian consumer-protection, food-safety, or other applicable laws.'),
      DocBlock(isSubheading: false, text: 'Thank you for choosing SeaWala.'),
    ]),
  ];
}
