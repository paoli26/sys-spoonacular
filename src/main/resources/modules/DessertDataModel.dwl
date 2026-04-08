%dw 2.0
import * from dw::core::Strings

import some from dw::core::Arrays
output application/json
fun calculatePrice(cents, servings) = 
    ((cents / 100) * servings * 0.92) as String {format: "0.00", locale: "US"} as Number
fun getDiets(item) = [
    ("Vegetarian") if (item.vegetarian == true),
    ("Vegan") if (item.vegan == true),
    ("Gluten Free") if (item.glutenFree == true),
    ("Dairy Free") if (item.dairyFree == true),
] filter ($ != null) joinBy ", "

var transcoTable = [
    { ingredient: "chocolate", diet: "vegan", chef: "Patrick Roger" },
    { ingredient: "chocolate", diet: "lacto ovo vegetarian", chef: "Christophe Michalak" },
    { ingredient: "apple", diet: "whole 30", chef: "Cédric Grolet" },
    { ingredient: "lemon", diet: "primal", chef: "Jessica Préalpato" },
    { ingredient: "vanilla", diet: "gluten free", chef: "Maxime Frédéric" },
    { ingredient: "praline", diet: "lacto ovo vegetarian", chef: "Philippe Conticini" },
    { ingredient: "coffee", diet: "vegan", chef: "Pierre Hermé" },
    { ingredient: "strawberries", diet: "lacto ovo vegetarian", chef: "Yann Couvreur" },
    { ingredient: "caramel", diet: "gluten free", chef: "Nicolas Paciello" },
    { ingredient: "pistachio", diet: "ketogenic", chef: "Amaury Guichon" },
    { ingredient: "honey", diet: "paleolithic", chef: "François Perret" },
    { ingredient: "cheese", diet: "ketogenic", chef: "Dominique Ansel" },
    { ingredient: "flour", diet: "vegetarian", chef: "Claire Heitzler" },
    { ingredient: "carrots", diet: "gluten free", chef: "Luc de Laet" },
    { ingredient: "almonds", diet: "gluten free", chef: "Nina Métayer" }
]
// fun getChef(ing, diet) = 
//     (transcoTable filter ($.ingredient == ing and $.diet == diet))[0].chef 
//     default "Paoliscake"

fun getChef(ingredientsList, dietsList) = do {
//    var currentDiet = dietsList[0] default ""
//    var match = transcoTable filter (table) -> (table.diet == currentDiet) and (ingredientsList.name some ($ == table.ingredient))
    var match = transcoTable filter (table) -> (dietsList contains table.diet ) and (ingredientsList.name some ($ == table.ingredient))
    ---
    match[0].chef default "Paoliscake"
} 
---
flatten(vars.desserts map (initial) -> 
    initial.details.results map (item) -> {
        "id_spoonacular": item.id,
        "name": initial.name, //  nom de la recherche parente
        "title": item.title,
        "image": item.image,
        "servings": item.servings,
        "health_score": item.healthScore,
        "likes": item.aggregateLikes,
        "cost": calculatePrice(item.pricePerServing, item.servings),
        "price": calculatePrice(item.pricePerServing, item.servings) * 3, 
        "diet": getDiets(item),
        "waiting_time": item.readyInMinutes,
        // "chef": getChef(item.extendedIngredients[0].name, item.diets[0]),
        "chef": getChef(item.extendedIngredients, item.diets),
        "ingredients": item.extendedIngredients map (ing) -> {
            "name": ing.name,
            "amount": ing.measures.metric.amount,
            "unit": ing.measures.metric.unitShort
        },
        "instructions": item.analyzedInstructions[0].steps map (instruction) -> {
            "step": instruction.number,
            "description": instruction.step
        }
    }
)
