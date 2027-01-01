// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(email) => "We sent a code to ${email}";

  static String m1(duration) => "Standard Delivery : ${duration} Working Days";

  static String m2(percent) => "${percent}% off";

  static String m3(fieldText) => "Enter ${fieldText}";

  static String m4(first, last) => "${first}, and ${last}";

  static String m5(count) =>
      "${Intl.plural(count, zero: 'No orders yet', one: '1 order', other: '${count} orders')}";

  static String m6(status) => "Your package has been ${status}.";

  static String m7(status) => "Package was ${status} on";

  static String m8(count) =>
      "${Intl.plural(count, zero: 'No products', one: '1 product', other: '${count} products')}";

  static String m9(state) => "We deliver in ${state}";

  static String m10(currency) => "Withdraw amount in ${currency}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "Back_to_home": MessageLookupByLibrary.simpleMessage("Back To Home"),
    "No_Shipping_information_to_Show": MessageLookupByLibrary.simpleMessage(
      "No Shipping Information To Show",
    ),
    "Select_shipping_method": MessageLookupByLibrary.simpleMessage(
      "Select Shipping Method",
    ),
    "Welcome": MessageLookupByLibrary.simpleMessage("Welcome"),
    "acceptAndContinue": MessageLookupByLibrary.simpleMessage(
      "Accept and continue",
    ),
    "accept_terms_first": MessageLookupByLibrary.simpleMessage(
      "Please accept the Terms & Conditions first",
    ),
    "addDeliveryAddressFirst": MessageLookupByLibrary.simpleMessage(
      "Add your delivery address to continue",
    ),
    "add_address": MessageLookupByLibrary.simpleMessage("Add New Address"),
    "add_to_cart": MessageLookupByLibrary.simpleMessage("Add To Cart"),
    "address": MessageLookupByLibrary.simpleMessage("Street name"),
    "addressDetails": MessageLookupByLibrary.simpleMessage("Address details"),
    "addressDetailsHint": MessageLookupByLibrary.simpleMessage(
      "Street, building, floor, apartment",
    ),
    "address_deleted": MessageLookupByLibrary.simpleMessage("Address deleted"),
    "address_name": MessageLookupByLibrary.simpleMessage("Address name"),
    "address_not_found": MessageLookupByLibrary.simpleMessage(
      "Address not found, pick it on the map",
    ),
    "address_saved": MessageLookupByLibrary.simpleMessage("Address saved"),
    "address_updated": MessageLookupByLibrary.simpleMessage("Address updated"),
    "all": MessageLookupByLibrary.simpleMessage("See All"),
    "all_order": MessageLookupByLibrary.simpleMessage("All Order"),
    "all_product": MessageLookupByLibrary.simpleMessage("All Product"),
    "all_taxes": MessageLookupByLibrary.simpleMessage("All taxes"),
    "already_have_account": MessageLookupByLibrary.simpleMessage(
      "Already have an account?  ",
    ),
    "already_in_cart": MessageLookupByLibrary.simpleMessage(
      "Product already in cart",
    ),
    "amount": MessageLookupByLibrary.simpleMessage("Amount"),
    "apply": MessageLookupByLibrary.simpleMessage("Apply"),
    "apply_at_checkout": MessageLookupByLibrary.simpleMessage(
      "The coupon will be applied at checkout",
    ),
    "appreciate_rating": MessageLookupByLibrary.simpleMessage(
      "We appreciate you taking the time to give a rating",
    ),
    "are_you_sure": MessageLookupByLibrary.simpleMessage("Are you sure"),
    "attributes": MessageLookupByLibrary.simpleMessage("Attributes"),
    "availableBalance": MessageLookupByLibrary.simpleMessage(
      "Available Balance",
    ),
    "back_online": MessageLookupByLibrary.simpleMessage(
      "Welcome back to online",
    ),
    "balance": MessageLookupByLibrary.simpleMessage("Balance"),
    "basic_info": MessageLookupByLibrary.simpleMessage("Basic Information"),
    "billing_info": MessageLookupByLibrary.simpleMessage("Billing Info"),
    "block": MessageLookupByLibrary.simpleMessage("Block"),
    "block_store": MessageLookupByLibrary.simpleMessage("Block store"),
    "block_store_body": MessageLookupByLibrary.simpleMessage(
      "You and this store will not be able to message each other. You can undo this in Settings > Blocked.",
    ),
    "block_user": MessageLookupByLibrary.simpleMessage("Block this user"),
    "block_user_body": MessageLookupByLibrary.simpleMessage(
      "You will no longer see this person\'s reviews. You can undo this in Settings > Blocked.",
    ),
    "blocked_empty": MessageLookupByLibrary.simpleMessage(
      "You haven\'t blocked anyone",
    ),
    "blocked_list": MessageLookupByLibrary.simpleMessage("Blocked"),
    "brands": MessageLookupByLibrary.simpleMessage("Brands"),
    "browseAsGuest": MessageLookupByLibrary.simpleMessage(
      "Browse without an account",
    ),
    "buy_now": MessageLookupByLibrary.simpleMessage("Buy Now"),
    "by_user": MessageLookupByLibrary.simpleMessage("by"),
    "camera": MessageLookupByLibrary.simpleMessage("Camera"),
    "campaign": MessageLookupByLibrary.simpleMessage("Campaign"),
    "can_be_empty": MessageLookupByLibrary.simpleMessage(
      "If you logged in using O-Auth, leave this field empty.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cant_be_empty": MessageLookupByLibrary.simpleMessage("Can not be empty"),
    "cart": MessageLookupByLibrary.simpleMessage("Cart"),
    "cart_item_added": MessageLookupByLibrary.simpleMessage("Added to cart"),
    "cart_item_removed": MessageLookupByLibrary.simpleMessage(
      "Removed from cart",
    ),
    "cart_limit_reached": MessageLookupByLibrary.simpleMessage(
      "Cart limit reached",
    ),
    "cash_on_delivery": MessageLookupByLibrary.simpleMessage(
      "Cash on delivery",
    ),
    "categories": MessageLookupByLibrary.simpleMessage("Categories"),
    "category": MessageLookupByLibrary.simpleMessage("Featured Categories"),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "charge": MessageLookupByLibrary.simpleMessage("Charge"),
    "chat": MessageLookupByLibrary.simpleMessage("Chat"),
    "chatWithDeliveryPartner": MessageLookupByLibrary.simpleMessage(
      "Chat With Delivery Partner",
    ),
    "chatWithDeliveryman": MessageLookupByLibrary.simpleMessage(
      "Chat with deliveryman",
    ),
    "chatWithSeller": MessageLookupByLibrary.simpleMessage("Chat With Seller"),
    "check_internet": MessageLookupByLibrary.simpleMessage(
      "Check your Internet connection",
    ),
    "checkout": MessageLookupByLibrary.simpleMessage("Checkout"),
    "choose_address": MessageLookupByLibrary.simpleMessage("Choose Address"),
    "choose_attributes": MessageLookupByLibrary.simpleMessage(
      "Choose attributes",
    ),
    "city": MessageLookupByLibrary.simpleMessage("City"),
    "city_name": MessageLookupByLibrary.simpleMessage("City"),
    "claim": MessageLookupByLibrary.simpleMessage("Claim"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "close_ticket": MessageLookupByLibrary.simpleMessage("Close Ticket"),
    "cod_not_available": MessageLookupByLibrary.simpleMessage(
      "Cash on delivery is not available",
    ),
    "codeSentTo": m0,
    "codeTitle": MessageLookupByLibrary.simpleMessage("Enter the code"),
    "complete_payment": MessageLookupByLibrary.simpleMessage(
      "Complete Payment",
    ),
    "configLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Config Load Failed",
    ),
    "confirmCancel": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to cancel the process and start over?",
    ),
    "confirm_password": MessageLookupByLibrary.simpleMessage(
      "Confirm Password",
    ),
    "contact": MessageLookupByLibrary.simpleMessage("Contact"),
    "contact_provider": MessageLookupByLibrary.simpleMessage(
      "Please contact your provider",
    ),
    "continue_on_web": MessageLookupByLibrary.simpleMessage(
      "Continue on the web",
    ),
    "continue_shopping": MessageLookupByLibrary.simpleMessage(
      "Continue Shopping",
    ),
    "conversionRate": MessageLookupByLibrary.simpleMessage("Conversion rate"),
    "country": MessageLookupByLibrary.simpleMessage("Country"),
    "couponWillApply": MessageLookupByLibrary.simpleMessage(
      "The coupon will be applied at checkout",
    ),
    "coupon_code": MessageLookupByLibrary.simpleMessage("Coupon Code"),
    "create_account": MessageLookupByLibrary.simpleMessage("Create Account"),
    "create_billing": MessageLookupByLibrary.simpleMessage(
      "Create billing address",
    ),
    "create_ticket": MessageLookupByLibrary.simpleMessage(
      "Create Support Ticket",
    ),
    "createdAt": MessageLookupByLibrary.simpleMessage("Created at"),
    "creating_ticket": MessageLookupByLibrary.simpleMessage(
      "Creating ticket...",
    ),
    "currency": MessageLookupByLibrary.simpleMessage("Currency"),
    "current_pass": MessageLookupByLibrary.simpleMessage("current password"),
    "customInformation": MessageLookupByLibrary.simpleMessage(
      "Custom Information",
    ),
    "customer_support": MessageLookupByLibrary.simpleMessage(
      "Customer Support",
    ),
    "date": MessageLookupByLibrary.simpleMessage("Date"),
    "days": MessageLookupByLibrary.simpleMessage("days"),
    "deal_of_the_day": MessageLookupByLibrary.simpleMessage("Deal of the Day"),
    "delete_account": MessageLookupByLibrary.simpleMessage("Delete my account"),
    "delete_account_body": MessageLookupByLibrary.simpleMessage(
      "Your account and your personal data (name, email, phone, addresses, wishlist) will be deleted and you will not be able to sign in again. Past orders stay in the records without your details. This cannot be undone.",
    ),
    "delete_account_confirm": MessageLookupByLibrary.simpleMessage(
      "Delete permanently",
    ),
    "delete_account_title": MessageLookupByLibrary.simpleMessage(
      "Delete your account?",
    ),
    "deleted": MessageLookupByLibrary.simpleMessage("Deleted"),
    "deliveryAddress": MessageLookupByLibrary.simpleMessage("Delivery address"),
    "deliveryDuration": m1,
    "deposit": MessageLookupByLibrary.simpleMessage("Deposit"),
    "depositFailed": MessageLookupByLibrary.simpleMessage("Deposit Failed"),
    "depositHistory": MessageLookupByLibrary.simpleMessage("Deposit history"),
    "depositMethod": MessageLookupByLibrary.simpleMessage("Deposit Method"),
    "depositProcessing": MessageLookupByLibrary.simpleMessage(
      "Deposit Processing",
    ),
    "depositSuccess": MessageLookupByLibrary.simpleMessage("Deposit Success"),
    "deposit_amount": MessageLookupByLibrary.simpleMessage("Deposit amount"),
    "description": MessageLookupByLibrary.simpleMessage("Description"),
    "details": MessageLookupByLibrary.simpleMessage("Details"),
    "digital_order": MessageLookupByLibrary.simpleMessage("Digital Orders"),
    "digital_products": MessageLookupByLibrary.simpleMessage(
      "Digital Products",
    ),
    "discount": MessageLookupByLibrary.simpleMessage("Discount"),
    "discountPercent": m2,
    "donot_have_account": MessageLookupByLibrary.simpleMessage(
      "Do not have an account?  ",
    ),
    "download_error": MessageLookupByLibrary.simpleMessage("Download failed"),
    "duration": MessageLookupByLibrary.simpleMessage("Duration"),
    "edit_address": MessageLookupByLibrary.simpleMessage("Edit address"),
    "edit_profile": MessageLookupByLibrary.simpleMessage("Edit Profile"),
    "egHomeOffice": MessageLookupByLibrary.simpleMessage("e.g home, office"),
    "email": MessageLookupByLibrary.simpleMessage("E-Mail"),
    "email_required": MessageLookupByLibrary.simpleMessage("Email is required"),
    "enableLocSer": MessageLookupByLibrary.simpleMessage(
      "Please enable location service",
    ),
    "enterEmail": MessageLookupByLibrary.simpleMessage("Enter Email address"),
    "enterFieldName": m3,
    "enterOtp": MessageLookupByLibrary.simpleMessage("Enter your otp"),
    "enter_amount_hint": MessageLookupByLibrary.simpleMessage("Enter amount"),
    "enter_coupon": MessageLookupByLibrary.simpleMessage(
      "Enter coupon code here",
    ),
    "enter_name": MessageLookupByLibrary.simpleMessage("Enter Your Name"),
    "enter_tracking_id": MessageLookupByLibrary.simpleMessage(
      "Enter your tracking Id",
    ),
    "enter_valid_Name": MessageLookupByLibrary.simpleMessage(
      "Enter Valid Number",
    ),
    "enter_valid_email": MessageLookupByLibrary.simpleMessage(
      "Enter Valid Email",
    ),
    "errorDetails": MessageLookupByLibrary.simpleMessage("Error Details"),
    "estimate_time": MessageLookupByLibrary.simpleMessage("Estimated Time"),
    "evening": MessageLookupByLibrary.simpleMessage("Good Evening"),
    "exit": MessageLookupByLibrary.simpleMessage("exit"),
    "exit_payment": MessageLookupByLibrary.simpleMessage("Exit payment page"),
    "expireAt": MessageLookupByLibrary.simpleMessage("Expire at"),
    "expired": MessageLookupByLibrary.simpleMessage("Expired"),
    "facebook": MessageLookupByLibrary.simpleMessage("Facebook"),
    "fb_tracking_body": MessageLookupByLibrary.simpleMessage(
      "To sign in with the Facebook app you already use, iPhone needs the tracking permission, which is off now.\n\nIn Settings: Privacy & Security > Tracking, turn on \"Allow Apps to Request to Track\", then turn on ElBazar.\n\nOr continue without it and sign in on the web page.",
    ),
    "fb_tracking_title": MessageLookupByLibrary.simpleMessage(
      "Open the Facebook app",
    ),
    "featured_products": MessageLookupByLibrary.simpleMessage(
      "Featured Products",
    ),
    "field_required": MessageLookupByLibrary.simpleMessage(
      "This field is required",
    ),
    "file": MessageLookupByLibrary.simpleMessage("File"),
    "files": MessageLookupByLibrary.simpleMessage("Files"),
    "filters": MessageLookupByLibrary.simpleMessage("Filters"),
    "finalAmount": MessageLookupByLibrary.simpleMessage("Final Amount"),
    "first_name": MessageLookupByLibrary.simpleMessage("First name"),
    "flash_deals": MessageLookupByLibrary.simpleMessage("Flash Deals"),
    "flash_product": MessageLookupByLibrary.simpleMessage("Flash Product"),
    "flash_sub": MessageLookupByLibrary.simpleMessage(
      "Get\'em before they\'re gone!",
    ),
    "follow": MessageLookupByLibrary.simpleMessage("Follow"),
    "followed_store": MessageLookupByLibrary.simpleMessage("Followed Store"),
    "followers": MessageLookupByLibrary.simpleMessage("followers"),
    "forgetPass": MessageLookupByLibrary.simpleMessage("Forgot Password?"),
    "forgotHint": MessageLookupByLibrary.simpleMessage(
      "Enter your email and we will send you a code",
    ),
    "free": MessageLookupByLibrary.simpleMessage("Free"),
    "fromRedeeming": MessageLookupByLibrary.simpleMessage(
      "from redeeming this reward.",
    ),
    "fromYourAccountNote": MessageLookupByLibrary.simpleMessage(
      "From your account. You can change them for this order.",
    ),
    "fullName": MessageLookupByLibrary.simpleMessage("Full name"),
    "full_details": MessageLookupByLibrary.simpleMessage("Full Details"),
    "full_name": MessageLookupByLibrary.simpleMessage("Name"),
    "gallery": MessageLookupByLibrary.simpleMessage("Gallery"),
    "getStarted": MessageLookupByLibrary.simpleMessage("Get started"),
    "get_in_touch": MessageLookupByLibrary.simpleMessage("Get In Touch"),
    "google": MessageLookupByLibrary.simpleMessage("Google"),
    "grantLocPermission": MessageLookupByLibrary.simpleMessage(
      "Please grant location permission",
    ),
    "guest": MessageLookupByLibrary.simpleMessage("Guest"),
    "have_question": MessageLookupByLibrary.simpleMessage(
      "Have any question?Reach directly to our",
    ),
    "hello": MessageLookupByLibrary.simpleMessage("Hello"),
    "hello_guest": MessageLookupByLibrary.simpleMessage("Hello Guest"),
    "help": MessageLookupByLibrary.simpleMessage("Help"),
    "helpline": MessageLookupByLibrary.simpleMessage("Helpline"),
    "helpline_subtitle": MessageLookupByLibrary.simpleMessage(
      "Have questions or need to report an issue with our product or service? We have got you covered.",
    ),
    "hey": MessageLookupByLibrary.simpleMessage("hey..."),
    "high_to_low": MessageLookupByLibrary.simpleMessage("High to low"),
    "home": MessageLookupByLibrary.simpleMessage("Home"),
    "i_accept": MessageLookupByLibrary.simpleMessage("I accept"),
    "image_not_valid": MessageLookupByLibrary.simpleMessage(
      "This image cannot be shown",
    ),
    "in_stock": MessageLookupByLibrary.simpleMessage("In stock"),
    "inconvenience": MessageLookupByLibrary.simpleMessage(
      "We are sorry for the inconvenience. We will be back shortly",
    ),
    "insufficient_balance": MessageLookupByLibrary.simpleMessage(
      "Insufficient balance",
    ),
    "invalid_email": MessageLookupByLibrary.simpleMessage(
      "Email address is not valid",
    ),
    "invalid_id": MessageLookupByLibrary.simpleMessage("Invalid ID"),
    "invalid_phone": MessageLookupByLibrary.simpleMessage(
      "Phone number is not valid",
    ),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "language_and_currency": MessageLookupByLibrary.simpleMessage(
      "Language & Currency",
    ),
    "last_name": MessageLookupByLibrary.simpleMessage("Last name"),
    "last_update_on": MessageLookupByLibrary.simpleMessage("Last update on"),
    "latitude": MessageLookupByLibrary.simpleMessage("Lat"),
    "links_bigger_code": MessageLookupByLibrary.simpleMessage(
      "Show the code bigger",
    ),
    "links_call": MessageLookupByLibrary.simpleMessage("Call"),
    "links_call_now": MessageLookupByLibrary.simpleMessage("Call"),
    "links_cannot_open": MessageLookupByLibrary.simpleMessage(
      "The link did not open. Try again.",
    ),
    "links_card_title": MessageLookupByLibrary.simpleMessage(
      "All the store pages in one code",
    ),
    "links_close": MessageLookupByLibrary.simpleMessage("Close"),
    "links_code": MessageLookupByLibrary.simpleMessage("Store code"),
    "links_contact_title": MessageLookupByLibrary.simpleMessage(
      "Talk to the store",
    ),
    "links_copied": MessageLookupByLibrary.simpleMessage("Link copied"),
    "links_copy": MessageLookupByLibrary.simpleMessage("Copy"),
    "links_copy_number": MessageLookupByLibrary.simpleMessage(
      "Copy the number",
    ),
    "links_google_email": MessageLookupByLibrary.simpleMessage(
      "Google and email",
    ),
    "links_message": MessageLookupByLibrary.simpleMessage("Message"),
    "links_names": m4,
    "links_none": MessageLookupByLibrary.simpleMessage(
      "This store has no links yet.",
    ),
    "links_number_copied": MessageLookupByLibrary.simpleMessage(
      "Number copied",
    ),
    "links_open": MessageLookupByLibrary.simpleMessage("Open the links"),
    "links_open_here": MessageLookupByLibrary.simpleMessage(
      "Open the links on this phone",
    ),
    "links_page_title": MessageLookupByLibrary.simpleMessage("Store links"),
    "links_picture_not_saved": MessageLookupByLibrary.simpleMessage(
      "The picture was not saved. Allow the app to add photos, then try again.",
    ),
    "links_picture_saved": MessageLookupByLibrary.simpleMessage(
      "The picture is in your photos",
    ),
    "links_save_picture": MessageLookupByLibrary.simpleMessage("Save picture"),
    "links_scan": MessageLookupByLibrary.simpleMessage(
      "Scan the code and follow us everywhere",
    ),
    "links_scan_other": MessageLookupByLibrary.simpleMessage(
      "Scan the code from another phone, or send the link.",
    ),
    "links_send": MessageLookupByLibrary.simpleMessage("Message"),
    "links_share": MessageLookupByLibrary.simpleMessage("Share"),
    "links_sites": MessageLookupByLibrary.simpleMessage("Other sites"),
    "links_social": MessageLookupByLibrary.simpleMessage("Social media"),
    "links_verified": MessageLookupByLibrary.simpleMessage("Verified store"),
    "links_whatsapp": MessageLookupByLibrary.simpleMessage("WhatsApp"),
    "loading_msg": MessageLookupByLibrary.simpleMessage("Loading..."),
    "location": MessageLookupByLibrary.simpleMessage("Location"),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "login_failed": MessageLookupByLibrary.simpleMessage(
      "Login failed, try again",
    ),
    "login_now": MessageLookupByLibrary.simpleMessage("Login now"),
    "login_subtitle": MessageLookupByLibrary.simpleMessage(
      "Enter your email and password to get access your account",
    ),
    "login_to_account": MessageLookupByLibrary.simpleMessage(
      "Login To Your Account",
    ),
    "login_to_continue": MessageLookupByLibrary.simpleMessage(
      "Please Login to continue",
    ),
    "login_to_order_whatsapp": MessageLookupByLibrary.simpleMessage(
      "Please log in to order via WhatsApp",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "longitude": MessageLookupByLibrary.simpleMessage("Lng"),
    "low_to_high": MessageLookupByLibrary.simpleMessage("Low to high"),
    "maintenance": MessageLookupByLibrary.simpleMessage("Under Maintenance"),
    "max": MessageLookupByLibrary.simpleMessage("Max"),
    "message": MessageLookupByLibrary.simpleMessage("Message"),
    "message_required": MessageLookupByLibrary.simpleMessage(
      "Write a message first",
    ),
    "min": MessageLookupByLibrary.simpleMessage("Min"),
    "moreToPlaceOrder": MessageLookupByLibrary.simpleMessage(
      "more to place order",
    ),
    "morning": MessageLookupByLibrary.simpleMessage("Good Morning"),
    "msgAppreciateRating": MessageLookupByLibrary.simpleMessage(
      "We appreciate you taking the time to give a rating",
    ),
    "msgSelectOnMap": MessageLookupByLibrary.simpleMessage(
      "Please select address on map",
    ),
    "msgSelectWithdrawalMethod": MessageLookupByLibrary.simpleMessage(
      "To get withdrawal information, first select a withdrawal method from the list below.",
    ),
    "msgSomethingWrongWithdraw": MessageLookupByLibrary.simpleMessage(
      "Something went wrong while requesting withdraw",
    ),
    "my_order": MessageLookupByLibrary.simpleMessage("My Order"),
    "name_required": MessageLookupByLibrary.simpleMessage("Name is required"),
    "newChat": MessageLookupByLibrary.simpleMessage("New"),
    "newPassHint": MessageLookupByLibrary.simpleMessage(
      "Pick a password you do not use anywhere else",
    ),
    "newPassTitle": MessageLookupByLibrary.simpleMessage("New password"),
    "new_arrivals": MessageLookupByLibrary.simpleMessage("New Arrivals"),
    "new_pass": MessageLookupByLibrary.simpleMessage("New password"),
    "next": MessageLookupByLibrary.simpleMessage("Next"),
    "next_pay": MessageLookupByLibrary.simpleMessage("Next Pay"),
    "night": MessageLookupByLibrary.simpleMessage("Good Night"),
    "no": MessageLookupByLibrary.simpleMessage("No"),
    "noFlashDealFound": MessageLookupByLibrary.simpleMessage(
      "No Flash Deal Found",
    ),
    "noThanks": MessageLookupByLibrary.simpleMessage("No thanks"),
    "no_attribute": MessageLookupByLibrary.simpleMessage("No attribute found"),
    "no_file_selected": MessageLookupByLibrary.simpleMessage(
      "No file selected",
    ),
    "no_image_selected": MessageLookupByLibrary.simpleMessage(
      "No image selected",
    ),
    "no_item_found": MessageLookupByLibrary.simpleMessage("No Item Found"),
    "no_more_messages": MessageLookupByLibrary.simpleMessage(
      "No more messages",
    ),
    "no_order_id": MessageLookupByLibrary.simpleMessage("No order number"),
    "no_thanks": MessageLookupByLibrary.simpleMessage("No, Thanks!"),
    "noon": MessageLookupByLibrary.simpleMessage("Good Afternoon"),
    "not_authorized": MessageLookupByLibrary.simpleMessage("Not Authorized"),
    "not_installed": MessageLookupByLibrary.simpleMessage(
      "Your software is not installed yet",
    ),
    "not_logged_in_order_warn": MessageLookupByLibrary.simpleMessage(
      "It seems you are not Logged in.\nCopy your order ID to track your order later.",
    ),
    "nothing_to_search": MessageLookupByLibrary.simpleMessage(
      "Type something to search",
    ),
    "nothing_to_show": MessageLookupByLibrary.simpleMessage("Nothing To Show"),
    "offlinePayment": MessageLookupByLibrary.simpleMessage("Offline Payment"),
    "offline_payment_tab": MessageLookupByLibrary.simpleMessage(
      "Manual transfer",
    ),
    "ok": MessageLookupByLibrary.simpleMessage("OK"),
    "online_payment_tab": MessageLookupByLibrary.simpleMessage(
      "Online payment",
    ),
    "open_order": MessageLookupByLibrary.simpleMessage("Open order"),
    "open_settings_btn": MessageLookupByLibrary.simpleMessage("Open Settings"),
    "or": MessageLookupByLibrary.simpleMessage("or"),
    "order": MessageLookupByLibrary.simpleMessage("Order"),
    "order_confirm": MessageLookupByLibrary.simpleMessage("Order Confirm"),
    "order_details": MessageLookupByLibrary.simpleMessage("Order Details"),
    "order_history": MessageLookupByLibrary.simpleMessage("Order History"),
    "order_id": MessageLookupByLibrary.simpleMessage("Order Id"),
    "order_info": MessageLookupByLibrary.simpleMessage("Order Info"),
    "order_not_found": MessageLookupByLibrary.simpleMessage("Order not found"),
    "order_page": MessageLookupByLibrary.simpleMessage("Order Page"),
    "order_place_successfully": MessageLookupByLibrary.simpleMessage(
      "Your order has been placed successfully.",
    ),
    "order_placed_note": MessageLookupByLibrary.simpleMessage(
      "Order was placed successfully",
    ),
    "order_placement": MessageLookupByLibrary.simpleMessage("Order Placement"),
    "order_successful": MessageLookupByLibrary.simpleMessage(
      "Order Successful",
    ),
    "order_timeline": MessageLookupByLibrary.simpleMessage("Order Timeline"),
    "orders": MessageLookupByLibrary.simpleMessage("Orders"),
    "orders_count": m5,
    "original": MessageLookupByLibrary.simpleMessage("Original"),
    "originalAmount": MessageLookupByLibrary.simpleMessage("Original Amount"),
    "otp": MessageLookupByLibrary.simpleMessage("One time password (OTP)"),
    "package": MessageLookupByLibrary.simpleMessage("Package"),
    "packageStatusName": m6,
    "packageWasStatusOn": m7,
    "page_not_found": MessageLookupByLibrary.simpleMessage("Page not found"),
    "pass_not_match": MessageLookupByLibrary.simpleMessage(
      "Password did not match",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pay_now": MessageLookupByLibrary.simpleMessage("Pay now"),
    "payable": MessageLookupByLibrary.simpleMessage("Payable"),
    "paymentInformation": MessageLookupByLibrary.simpleMessage(
      "Payment information",
    ),
    "paymentOptions": MessageLookupByLibrary.simpleMessage("Payment options"),
    "paymentProcessMsg": MessageLookupByLibrary.simpleMessage(
      "Please wait while we process your payment",
    ),
    "paymentProcessing": MessageLookupByLibrary.simpleMessage(
      "Payment Processing",
    ),
    "paymentViaWallet": MessageLookupByLibrary.simpleMessage(
      "Payment VIA Wallet",
    ),
    "payment_failed": MessageLookupByLibrary.simpleMessage("Payment Failed"),
    "payment_failed_massage": MessageLookupByLibrary.simpleMessage(
      "Something went wrong with your payment",
    ),
    "payment_info": MessageLookupByLibrary.simpleMessage("Payment Info"),
    "payment_method": MessageLookupByLibrary.simpleMessage("Payment Method"),
    "payment_status": MessageLookupByLibrary.simpleMessage("Payment Status"),
    "payment_success": MessageLookupByLibrary.simpleMessage("Payment Success"),
    "payment_success_massage": MessageLookupByLibrary.simpleMessage(
      "Your payment has been successfully processed",
    ),
    "payment_wait": MessageLookupByLibrary.simpleMessage("Payment Processing"),
    "payment_wait_massage": MessageLookupByLibrary.simpleMessage(
      "Please wait while we process your payment",
    ),
    "pending": MessageLookupByLibrary.simpleMessage("Pending"),
    "phone": MessageLookupByLibrary.simpleMessage("Phone"),
    "pickImage": MessageLookupByLibrary.simpleMessage("Pick Image"),
    "pickOnMap": MessageLookupByLibrary.simpleMessage("Pick on the map"),
    "point": MessageLookupByLibrary.simpleMessage("Point"),
    "points": MessageLookupByLibrary.simpleMessage("points"),
    "points_earned": MessageLookupByLibrary.simpleMessage("Points earned"),
    "postBalance": MessageLookupByLibrary.simpleMessage("Post Balance"),
    "previous": MessageLookupByLibrary.simpleMessage("Previous"),
    "product": MessageLookupByLibrary.simpleMessage("Product"),
    "productOptions": MessageLookupByLibrary.simpleMessage("Product Options"),
    "product_details": MessageLookupByLibrary.simpleMessage("Product Details"),
    "product_out_of_stock": MessageLookupByLibrary.simpleMessage(
      "Product out of stock",
    ),
    "products": MessageLookupByLibrary.simpleMessage("Products"),
    "products_count": m8,
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "rate": MessageLookupByLibrary.simpleMessage("Rate"),
    "ready_for_payment": MessageLookupByLibrary.simpleMessage(
      "Ready For Payment",
    ),
    "reason_fraud": MessageLookupByLibrary.simpleMessage("Fraud or misleading"),
    "reason_harassment": MessageLookupByLibrary.simpleMessage(
      "Harassment or threats",
    ),
    "reason_offensive": MessageLookupByLibrary.simpleMessage(
      "Offensive or inappropriate content",
    ),
    "reason_other": MessageLookupByLibrary.simpleMessage("Something else"),
    "reason_spam": MessageLookupByLibrary.simpleMessage("Spam or advertising"),
    "receivable": MessageLookupByLibrary.simpleMessage("Receivable"),
    "receiver": MessageLookupByLibrary.simpleMessage("Receiver"),
    "redeemPoint": MessageLookupByLibrary.simpleMessage("Redeem Point"),
    "redeemed": MessageLookupByLibrary.simpleMessage("Redeemed"),
    "redeemedAt": MessageLookupByLibrary.simpleMessage("Redeemed at"),
    "reg_subtitle": MessageLookupByLibrary.simpleMessage(
      "Please Enter valid information to access your account",
    ),
    "region": MessageLookupByLibrary.simpleMessage("Region"),
    "register_now": MessageLookupByLibrary.simpleMessage("Register now"),
    "register_with_email": MessageLookupByLibrary.simpleMessage(
      "Also register for an account with the provided email address",
    ),
    "registration": MessageLookupByLibrary.simpleMessage("Registration"),
    "related_product": MessageLookupByLibrary.simpleMessage("Related Product"),
    "reload": MessageLookupByLibrary.simpleMessage("Reload"),
    "reply_label": MessageLookupByLibrary.simpleMessage("Reply"),
    "report_details_hint": MessageLookupByLibrary.simpleMessage(
      "More details (optional)",
    ),
    "report_review": MessageLookupByLibrary.simpleMessage("Report review"),
    "report_store": MessageLookupByLibrary.simpleMessage("Report store"),
    "reset": MessageLookupByLibrary.simpleMessage("reset"),
    "resetPass": MessageLookupByLibrary.simpleMessage("Reset password"),
    "retry": MessageLookupByLibrary.simpleMessage("retry"),
    "return_home": MessageLookupByLibrary.simpleMessage("Return Home"),
    "review": MessageLookupByLibrary.simpleMessage("Review"),
    "reward": MessageLookupByLibrary.simpleMessage("Reward"),
    "rewardLogs": MessageLookupByLibrary.simpleMessage("Reward Logs"),
    "rewardPoint": MessageLookupByLibrary.simpleMessage("Reward Point"),
    "rewardRedeem": MessageLookupByLibrary.simpleMessage("Reward Redeem"),
    "saveAndLogin": MessageLookupByLibrary.simpleMessage("Save"),
    "searchByTrxNumber": MessageLookupByLibrary.simpleMessage(
      "Search by trx number",
    ),
    "searchProductOrStore": MessageLookupByLibrary.simpleMessage(
      "Search products or stores",
    ),
    "search_brands": MessageLookupByLibrary.simpleMessage("Search Brands"),
    "search_categories": MessageLookupByLibrary.simpleMessage(
      "Search Categories",
    ),
    "search_for_product": MessageLookupByLibrary.simpleMessage(
      "Search Product",
    ),
    "see_details": MessageLookupByLibrary.simpleMessage("See Details"),
    "select": MessageLookupByLibrary.simpleMessage("Select"),
    "selectCity": MessageLookupByLibrary.simpleMessage("Select City"),
    "selectCountry": MessageLookupByLibrary.simpleMessage("Select Country"),
    "selectLocation": MessageLookupByLibrary.simpleMessage("Select Location"),
    "selectState": MessageLookupByLibrary.simpleMessage("Select State"),
    "select_billing": MessageLookupByLibrary.simpleMessage(
      "Please select a billing address",
    ),
    "select_item_digital": MessageLookupByLibrary.simpleMessage(
      "Select an item",
    ),
    "select_payment_first": MessageLookupByLibrary.simpleMessage(
      "Please select a payment method",
    ),
    "select_payment_method": MessageLookupByLibrary.simpleMessage(
      "Select Payment Method",
    ),
    "sellerChat": MessageLookupByLibrary.simpleMessage("Seller Chat"),
    "sendOTP": MessageLookupByLibrary.simpleMessage("Send OTP"),
    "sendToEmailText": MessageLookupByLibrary.simpleMessage(
      "Send OTP to this Email",
    ),
    "send_report": MessageLookupByLibrary.simpleMessage("Send report"),
    "server_error": MessageLookupByLibrary.simpleMessage(
      "Server problem, please try again later",
    ),
    "session_expired": MessageLookupByLibrary.simpleMessage(
      "Session expired, please log in again",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "ship_n_bill": MessageLookupByLibrary.simpleMessage("Ship and Bill to"),
    "shipped_order": MessageLookupByLibrary.simpleMessage("Shipped Order"),
    "shippingCost": MessageLookupByLibrary.simpleMessage("Shipping Cost"),
    "shipping_address": MessageLookupByLibrary.simpleMessage(
      "Shipping Address",
    ),
    "shipping_by": MessageLookupByLibrary.simpleMessage("Shipping By"),
    "shipping_charge": MessageLookupByLibrary.simpleMessage("Shipping Charge"),
    "shipping_details": MessageLookupByLibrary.simpleMessage(
      "Shipping Information",
    ),
    "shipping_method": MessageLookupByLibrary.simpleMessage("Shipping Method"),
    "shopping": MessageLookupByLibrary.simpleMessage("Shopping"),
    "shopping_cart": MessageLookupByLibrary.simpleMessage("Shopping Cart"),
    "short_description": MessageLookupByLibrary.simpleMessage(
      "Short Description",
    ),
    "show_product": MessageLookupByLibrary.simpleMessage("Show product"),
    "sign_in_with_apple": MessageLookupByLibrary.simpleMessage(
      "Sign in with Apple",
    ),
    "skip": MessageLookupByLibrary.simpleMessage("Skip"),
    "social_terms_note": MessageLookupByLibrary.simpleMessage(
      "By continuing with Google, Facebook or Apple you agree to the Terms and Conditions",
    ),
    "something_went_wrong": MessageLookupByLibrary.simpleMessage(
      "Something Went Wrong",
    ),
    "sort_order": MessageLookupByLibrary.simpleMessage("Sort order"),
    "sort_with_price": MessageLookupByLibrary.simpleMessage("Sort With Price"),
    "spend": MessageLookupByLibrary.simpleMessage("Spend"),
    "standard_delivery": MessageLookupByLibrary.simpleMessage(
      "Standard Delivery",
    ),
    "state": MessageLookupByLibrary.simpleMessage("State"),
    "state_name": MessageLookupByLibrary.simpleMessage("State"),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "status_cancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "status_confirmed": MessageLookupByLibrary.simpleMessage("Confirmed"),
    "status_delivered": MessageLookupByLibrary.simpleMessage("Delivered"),
    "status_placed": MessageLookupByLibrary.simpleMessage("Order placed"),
    "status_processing": MessageLookupByLibrary.simpleMessage("Being prepared"),
    "status_returned": MessageLookupByLibrary.simpleMessage("Returned"),
    "status_shipped": MessageLookupByLibrary.simpleMessage("On the way"),
    "status_success": MessageLookupByLibrary.simpleMessage("Done"),
    "stock_out": MessageLookupByLibrary.simpleMessage("Stock out"),
    "store": MessageLookupByLibrary.simpleMessage("Store"),
    "store_blocked_note": MessageLookupByLibrary.simpleMessage(
      "You blocked this store. Unblock it from the menu above to send messages.",
    ),
    "streetName": MessageLookupByLibrary.simpleMessage("Street name"),
    "sub_total": MessageLookupByLibrary.simpleMessage("Sub Total"),
    "subject": MessageLookupByLibrary.simpleMessage("Subject"),
    "subject_required": MessageLookupByLibrary.simpleMessage(
      "Subject is required",
    ),
    "submit": MessageLookupByLibrary.simpleMessage("Submit"),
    "submit_order": MessageLookupByLibrary.simpleMessage("Submit Order"),
    "submit_without_account_warn": MessageLookupByLibrary.simpleMessage(
      "Submitting an order without creating an account will not allow you to track your order if you lose your order ID",
    ),
    "subtotal": MessageLookupByLibrary.simpleMessage("Sub Total"),
    "success": MessageLookupByLibrary.simpleMessage("Success"),
    "suggest_product": MessageLookupByLibrary.simpleMessage(
      "Suggested  Product",
    ),
    "summary": MessageLookupByLibrary.simpleMessage("Checkout Summary"),
    "support": MessageLookupByLibrary.simpleMessage("Support"),
    "support_contact": MessageLookupByLibrary.simpleMessage(
      "Support and contact",
    ),
    "support_ticket": MessageLookupByLibrary.simpleMessage("Support Ticket"),
    "sure_to_exit": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to exit?",
    ),
    "tap_to": MessageLookupByLibrary.simpleMessage("Tap To "),
    "tax": MessageLookupByLibrary.simpleMessage("Tax"),
    "taxAmount": MessageLookupByLibrary.simpleMessage("Tax amount"),
    "taxInformation": MessageLookupByLibrary.simpleMessage("Tax information"),
    "there_no_review": MessageLookupByLibrary.simpleMessage(
      "There are not any reviews for this product yet!!!",
    ),
    "ticket_is_closed": MessageLookupByLibrary.simpleMessage(
      "This ticket has been closed",
    ),
    "timerDay": MessageLookupByLibrary.simpleMessage("Day"),
    "timerHour": MessageLookupByLibrary.simpleMessage("Hr"),
    "timerMinute": MessageLookupByLibrary.simpleMessage("Min"),
    "timerSecond": MessageLookupByLibrary.simpleMessage("Sec"),
    "tnc": MessageLookupByLibrary.simpleMessage("Terms and Conditions"),
    "to_review": MessageLookupByLibrary.simpleMessage("To Review"),
    "total": MessageLookupByLibrary.simpleMessage("Total"),
    "totalPoints": MessageLookupByLibrary.simpleMessage("Total points"),
    "totalRewardPoints": MessageLookupByLibrary.simpleMessage(
      "Total Reward Points",
    ),
    "total_amount": MessageLookupByLibrary.simpleMessage("Total Amount"),
    "total_orders": MessageLookupByLibrary.simpleMessage("Total Orders"),
    "track_now": MessageLookupByLibrary.simpleMessage("Track Now"),
    "track_order": MessageLookupByLibrary.simpleMessage("Track Order"),
    "tracking_id": MessageLookupByLibrary.simpleMessage("Tracking Id"),
    "tracking_info": MessageLookupByLibrary.simpleMessage("Tracking Info"),
    "traditional": MessageLookupByLibrary.simpleMessage("Traditional"),
    "transactions": MessageLookupByLibrary.simpleMessage("Transactions"),
    "trx": MessageLookupByLibrary.simpleMessage("Trx"),
    "type_a_message": MessageLookupByLibrary.simpleMessage("Type a message"),
    "unblock": MessageLookupByLibrary.simpleMessage("Unblock"),
    "unfollow": MessageLookupByLibrary.simpleMessage("Unfollow"),
    "update": MessageLookupByLibrary.simpleMessage("Update"),
    "update_now": MessageLookupByLibrary.simpleMessage("Update now"),
    "update_password": MessageLookupByLibrary.simpleMessage("Update Password"),
    "update_required_message": MessageLookupByLibrary.simpleMessage(
      "A new version of the app is available. Please update to keep using it.",
    ),
    "update_required_title": MessageLookupByLibrary.simpleMessage(
      "Update required",
    ),
    "updated": MessageLookupByLibrary.simpleMessage("Updated"),
    "userAddress": MessageLookupByLibrary.simpleMessage("Your Addresses"),
    "userName": MessageLookupByLibrary.simpleMessage("User name"),
    "verify_otp": MessageLookupByLibrary.simpleMessage("Verify OTP"),
    "visit_store": MessageLookupByLibrary.simpleMessage("Visit Store"),
    "waOrder": MessageLookupByLibrary.simpleMessage("Whatsapp Order"),
    "wallet": MessageLookupByLibrary.simpleMessage("Wallet"),
    "wallet_payment": MessageLookupByLibrary.simpleMessage("Wallet payment"),
    "weDeliverIn": m9,
    "weight": MessageLookupByLibrary.simpleMessage("Weight"),
    "welcomeToElBazar": MessageLookupByLibrary.simpleMessage(
      "Welcome to El-Bazar",
    ),
    "willExpireIn": MessageLookupByLibrary.simpleMessage("will expire in"),
    "wishlist": MessageLookupByLibrary.simpleMessage("Wishlist"),
    "withdraw": MessageLookupByLibrary.simpleMessage("Withdraw"),
    "withdrawAmount": MessageLookupByLibrary.simpleMessage("Withdraw Amount"),
    "withdrawAmountIn": m10,
    "withdrawHistory": MessageLookupByLibrary.simpleMessage("Withdraw History"),
    "withdrawInformation": MessageLookupByLibrary.simpleMessage(
      "Withdraw Information",
    ),
    "withdrawLimit": MessageLookupByLibrary.simpleMessage("Withdraw Limit"),
    "withdrawMethod": MessageLookupByLibrary.simpleMessage("Withdraw Method"),
    "withdrawMethods": MessageLookupByLibrary.simpleMessage("Withdraw methods"),
    "withdrawNow": MessageLookupByLibrary.simpleMessage("Withdraw now"),
    "withdrawPreview": MessageLookupByLibrary.simpleMessage("WITHDRAW PREVIEW"),
    "withdrawRequest": MessageLookupByLibrary.simpleMessage("Withdraw Request"),
    "word_accepted": MessageLookupByLibrary.simpleMessage("Accepted"),
    "word_all": MessageLookupByLibrary.simpleMessage("All"),
    "word_answered": MessageLookupByLibrary.simpleMessage("Answered"),
    "word_closed": MessageLookupByLibrary.simpleMessage("Closed"),
    "word_expired": MessageLookupByLibrary.simpleMessage("Expired"),
    "word_high": MessageLookupByLibrary.simpleMessage("High"),
    "word_low": MessageLookupByLibrary.simpleMessage("Low"),
    "word_medium": MessageLookupByLibrary.simpleMessage("Medium"),
    "word_open": MessageLookupByLibrary.simpleMessage("Open"),
    "word_paid": MessageLookupByLibrary.simpleMessage("Paid"),
    "word_redeemed": MessageLookupByLibrary.simpleMessage("Redeemed"),
    "word_rejected": MessageLookupByLibrary.simpleMessage("Rejected"),
    "word_unpaid": MessageLookupByLibrary.simpleMessage("Unpaid"),
    "writeAReview": MessageLookupByLibrary.simpleMessage("Write A Review"),
    "write_a_review": MessageLookupByLibrary.simpleMessage("Write A Review"),
    "yes": MessageLookupByLibrary.simpleMessage("Yes"),
    "youWillGet": MessageLookupByLibrary.simpleMessage("You will get"),
    "yourDetails": MessageLookupByLibrary.simpleMessage("Your details"),
    "your_coupon": MessageLookupByLibrary.simpleMessage("Your coupon"),
    "your_order_placement_was_successful": MessageLookupByLibrary.simpleMessage(
      "Your Order Placement Was Successful",
    ),
    "your_order_ready_for_payment": MessageLookupByLibrary.simpleMessage(
      "Your order is ready for payment",
    ),
    "zip_code": MessageLookupByLibrary.simpleMessage("Zip Code"),
  };
}
