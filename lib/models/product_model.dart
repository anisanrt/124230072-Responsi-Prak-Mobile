class ProductModel {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;

  ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    required this.description,
    required this.category,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: int.tryParse(json["id"].toString()) ?? 0,
      title: json["title"] ?? "Nama Produk Tidak Diketahui",
      price: double.tryParse(json["price"].toString()) ?? 0.0,
      image:
          json["images"]?["jpg"]?["large_image_url"] ??
          json["images"]?["jpg"]?["image_url"] ??
          json["image"] ??
          "https://via.placeholder.com/80x120?text=No+Image",
      description: json["description"] ?? "Deskripsi tidak tersedia.",
      category: json["category"] ?? "Kategori tidak tersedia",
    );
  }
  Map<String, dynamic> toJsonCompact() {
    return {"id": id, "title": title, "image": image, "price": price};
  }

  factory ProductModel.fromCompact(Map<String, dynamic> json) {
    return ProductModel(
      id: json["id"],
      title: json["title"],
      price: (json["price"] ?? 0).toDouble(),
      image: json["image"],
      description: "",
      category: json["category"],
    );
  }
}
