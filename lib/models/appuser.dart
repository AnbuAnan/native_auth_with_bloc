import 'package:equatable/equatable.dart';

class Appuser extends Equatable {

  const Appuser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.website,
    required this.companyname,
    required this.city,
    required this.zipcode,
  });

  final int id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String website;
  final String companyname;
  final String city;
  final String zipcode;


  factory Appuser.fromJson(Map<String, dynamic> json) => Appuser(
    id: json["id"],
    name: json["name"],
    username: json["username"],
    email: json["email"],
    phone: json["phone"],
    website: json["website"],
    companyname: json["company"]["name"],
    city: json["address"]["city"],
    zipcode: json["address"]["zipcode"],
  );


  @override
  List<Object?> get props =>[id, name, username, email, phone, website, companyname, city, zipcode]; 
}