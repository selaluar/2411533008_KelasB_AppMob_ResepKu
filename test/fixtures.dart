// Data contoh untuk test: bentuknya sama dengan respons GET /recipes dummyjson.
// (Ditulis ulang di Modul 10 karena fixtures.dart dari Modul 8 tidak ada di project.)
const recipesJson = '''
{
  "recipes": [
    {
      "id": 1,
      "name": "Classic Margherita Pizza",
      "cuisine": "Italian",
      "difficulty": "Easy",
      "prepTimeMinutes": 20,
      "cookTimeMinutes": 15,
      "servings": 4,
      "caloriesPerServing": 300,
      "rating": 4.6,
      "image": "https://cdn.dummyjson.com/recipe-images/1.webp",
      "ingredients": ["Pizza dough", "Tomato sauce", "Fresh mozzarella cheese"],
      "instructions": ["Preheat the oven to 475F.", "Bake for 12-15 minutes."]
    },
    {
      "id": 2,
      "name": "Vegetarian Stir-Fry",
      "cuisine": "Asian",
      "difficulty": "Medium",
      "prepTimeMinutes": 15,
      "cookTimeMinutes": 20,
      "servings": 3,
      "caloriesPerServing": 250,
      "rating": 4.7,
      "image": "https://cdn.dummyjson.com/recipe-images/2.webp",
      "ingredients": ["Tofu", "Broccoli", "Soy sauce"],
      "instructions": ["Stir-fry the tofu.", "Add vegetables and sauce."]
    },
    {
      "id": 3,
      "name": "Chocolate Chip Cookies",
      "cuisine": "American",
      "difficulty": "Easy",
      "prepTimeMinutes": 15,
      "cookTimeMinutes": 10,
      "servings": 24,
      "caloriesPerServing": 150,
      "rating": 4.9,
      "image": "https://cdn.dummyjson.com/recipe-images/3.webp",
      "ingredients": ["Butter", "Sugar", "Chocolate chips"],
      "instructions": ["Mix the dough.", "Bake for 10 minutes."]
    }
  ],
  "total": 3,
  "skip": 0,
  "limit": 3
}
''';
