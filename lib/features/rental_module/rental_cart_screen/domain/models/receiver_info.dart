class ReceiverInfo {
  final String name;
  final String phone;
  final String email;

  const ReceiverInfo({this.name = '', this.phone = '', this.email = ''});

  bool get isEmpty => name.isEmpty && phone.isEmpty && email.isEmpty;

  bool sameAs(ReceiverInfo other) => name == other.name && phone == other.phone && email == other.email;

  // Only what was filled in is sent; the server keeps a field the customer left empty as null.
  Map<String, String> toJson() => {
    if(name.isNotEmpty) 'name': name,
    if(phone.isNotEmpty) 'phone': phone,
    if(email.isNotEmpty) 'email': email,
  };
}

// SUMMARY
// The person who will receive a rental trip: a name, phone and email, any of which may be left empty. It is what is
// sent as receiver_info when the trip is booked.
