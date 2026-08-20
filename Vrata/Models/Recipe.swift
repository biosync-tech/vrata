import Foundation

struct Recipe: Identifiable {
    let id: String
    let name: String
    let hindiName: String
    let description: String
    let cookingTime: String
    let difficulty: String
    let category: String
    let calories: Int
    let servings: Int
    let ingredients: [String]
    let instructions: [String]
    let tags: [String]
    let icon: String
    let ritu: String?

    init(id: String, name: String, hindiName: String, description: String,
         cookingTime: String, difficulty: String, category: String,
         calories: Int, servings: Int, ingredients: [String],
         instructions: [String], tags: [String], icon: String,
         ritu: String? = nil) {
        self.id = id
        self.name = name
        self.hindiName = hindiName
        self.description = description
        self.cookingTime = cookingTime
        self.difficulty = difficulty
        self.category = category
        self.calories = calories
        self.servings = servings
        self.ingredients = ingredients
        self.instructions = instructions
        self.tags = tags
        self.icon = icon
        self.ritu = ritu
    }

    static let sampleRecipes: [Recipe] = [
        Recipe(
            id: "1",
            name: "Sabudana Khichdi",
            hindiName: "साबूदाना खिचड़ी",
            description: "A light, flavorful dish made with tapioca pearls, peanuts, and potatoes. The quintessential Vrat food loved across India.",
            cookingTime: "25 mins",
            difficulty: "Easy",
            category: "ekadashi",
            calories: 280,
            servings: 2,
            ingredients: [
                "1 cup sabudana (tapioca pearls — large pearl variety at Indian grocery or Amazon), soaked overnight",
                "2 medium potatoes, cubed",
                "1/2 cup roasted peanuts, coarsely crushed",
                "2 green chilies, finely chopped",
                "1 tsp cumin seeds",
                "Fresh curry leaves (or fresh basil as a substitute)",
                "2 tbsp ghee (or coconut oil)",
                "Sendha namak / rock salt to taste (or Himalayan pink salt)",
                "Fresh lemon juice",
                "Fresh coriander for garnish"
            ],
            instructions: [
                "Soak sabudana in water for 4-6 hours or overnight. Drain completely.",
                "Heat ghee in a pan. Add cumin seeds and let them splutter.",
                "Add green chilies, curry leaves, and cubed potatoes.",
                "Cook potatoes until golden and tender, about 8-10 minutes.",
                "Add drained sabudana and crushed peanuts. Mix gently.",
                "Cook on medium heat for 5-7 minutes, stirring occasionally.",
                "Season with sendha namak and lemon juice.",
                "Garnish with fresh coriander and serve hot."
            ],
            tags: ["Gluten-Free", "Vrat Special", "Quick"],
            icon: "🫕"
        ),
        Recipe(
            id: "2",
            name: "Kuttu Atta Puri",
            hindiName: "कुट्टू आटा पूरी",
            description: "Crispy buckwheat flour puris - a staple during Navratri and Ekadashi fasts. Light yet satisfying.",
            cookingTime: "20 mins",
            difficulty: "Easy",
            category: "ekadashi",
            calories: 180,
            servings: 4,
            ingredients: [
                "1 cup kuttu ka atta (buckwheat flour — Bob's Red Mill at Whole Foods or major grocery chains)",
                "1 medium boiled potato, mashed",
                "Sendha namak / rock salt to taste (or Himalayan pink salt)",
                "Water as needed",
                "Ghee or avocado oil for frying",
                "1/2 tsp black pepper"
            ],
            instructions: [
                "Mix kuttu atta, mashed potato, sendha namak, and black pepper.",
                "Knead into a smooth dough using water as needed.",
                "Divide into small balls and roll into puris.",
                "Heat ghee or oil in a kadhai.",
                "Deep fry puris until golden and puffed on both sides.",
                "Drain on paper towels and serve hot with chutney."
            ],
            tags: ["Deep-Fried", "Vrat Special", "Classic"],
            icon: "🫓"
        ),
        Recipe(
            id: "3",
            name: "Singhara Atta Halwa",
            hindiName: "सिंघाड़ा आटा हलवा",
            description: "Rich and sweet water chestnut flour halwa. Perfect for Ekadashi and Navratri.",
            cookingTime: "15 mins",
            difficulty: "Easy",
            category: "ekadashi",
            calories: 320,
            servings: 3,
            ingredients: [
                "1 cup singhara atta (water chestnut flour — Indian grocery stores or Amazon; no common Western substitute)",
                "1/2 cup ghee",
                "3/4 cup sugar (or coconut sugar)",
                "1.5 cups water",
                "1/4 tsp cardamom powder",
                "Chopped almonds and cashews for garnish"
            ],
            instructions: [
                "Heat ghee in a heavy-bottomed pan.",
                "Add singhara atta and roast on low heat for 5-6 minutes until fragrant.",
                "Dissolve sugar in warm water and add slowly to the roasted flour.",
                "Stir continuously to avoid lumps.",
                "Cook until the halwa thickens and leaves the sides of the pan.",
                "Add cardamom powder, garnish with nuts and serve warm."
            ],
            tags: ["Sweet", "Vrat Special", "Rich"],
            icon: "🍮"
        ),
        Recipe(
            id: "4",
            name: "Makhana Kheer",
            hindiName: "मखाना खीर",
            description: "Creamy fox nut pudding slow-cooked in milk with saffron and cardamom. A luxurious fasting dessert.",
            cookingTime: "30 mins",
            difficulty: "Medium",
            category: "purnima",
            calories: 260,
            servings: 4,
            ingredients: [
                "2 cups makhana (fox nuts / lotus seeds — Indian grocery stores, Whole Foods, or Amazon)",
                "1 liter full-fat milk (or oat milk for dairy-free version)",
                "1/2 cup sugar (or maple syrup)",
                "A few strands of saffron soaked in 2 tbsp warm milk",
                "1/4 tsp cardamom powder",
                "2 tbsp ghee (or coconut oil)",
                "Chopped pistachios and almonds for garnish"
            ],
            instructions: [
                "Roast makhana in ghee until crispy and golden.",
                "Crush half the makhana coarsely, keep rest whole.",
                "Boil milk in a heavy pan and reduce by one-third.",
                "Add crushed and whole makhana to the milk.",
                "Simmer for 15 minutes, stirring occasionally.",
                "Add sugar, saffron milk, and cardamom powder.",
                "Cook for 5 more minutes. Garnish with nuts.",
                "Serve warm or chilled."
            ],
            tags: ["Sweet", "Purnima Special", "Creamy"],
            icon: "🥛"
        ),
        Recipe(
            id: "5",
            name: "Rajgira Paratha",
            hindiName: "राजगिरा पराठा",
            description: "Nutritious amaranth flour flatbread stuffed with spiced potato. High protein fasting bread.",
            cookingTime: "25 mins",
            difficulty: "Medium",
            category: "ekadashi",
            calories: 220,
            servings: 3,
            ingredients: [
                "1 cup rajgira atta (amaranth flour — Bob's Red Mill at Whole Foods, Target, and major grocery chains)",
                "2 boiled potatoes, mashed",
                "1 green chili, minced (or jalapeño)",
                "Fresh coriander / cilantro, chopped",
                "Sendha namak / rock salt to taste (or Himalayan pink salt)",
                "Ghee or olive oil for cooking",
                "1/2 tsp cumin powder"
            ],
            instructions: [
                "Mix rajgira atta with a little sendha namak and warm water.",
                "Knead into a soft dough. Let rest for 10 minutes.",
                "Mix mashed potato with chili, coriander, cumin, and salt for filling.",
                "Divide dough into balls, flatten, stuff with potato filling.",
                "Roll gently and cook on a hot tawa with ghee.",
                "Cook on both sides until golden brown.",
                "Serve hot with curd or green chutney."
            ],
            tags: ["High-Protein", "Vrat Special", "Stuffed"],
            icon: "🫓"
        ),
        Recipe(
            id: "6",
            name: "Lauki Raita",
            hindiName: "लौकी रायता",
            description: "Cool and refreshing bottle gourd raita with cumin and mint. Perfect accompaniment to any fasting meal.",
            cookingTime: "15 mins",
            difficulty: "Easy",
            category: "purnima",
            calories: 90,
            servings: 2,
            ingredients: [
                "1 cup grated lauki (bottle gourd / calabash — Indian or Middle Eastern grocery; zucchini is a workable substitute)",
                "1.5 cups fresh curd (or plain Greek yogurt)",
                "1/2 tsp roasted cumin powder",
                "Fresh mint leaves, chopped",
                "Sendha namak / rock salt to taste",
                "A pinch of black pepper"
            ],
            instructions: [
                "Grate the lauki and squeeze out excess water.",
                "Boil the grated lauki until soft. Cool completely.",
                "Whisk curd until smooth.",
                "Mix in the cooled lauki, cumin powder, mint, and salt.",
                "Chill for 15 minutes before serving.",
                "Garnish with a sprinkle of cumin and mint."
            ],
            tags: ["Light", "Cooling", "Side Dish"],
            icon: "🥣"
        ),
        Recipe(
            id: "7",
            name: "Buckwheat Blueberry Pancakes",
            hindiName: "कुट्टू पैनकेक",
            description: "Fluffy grain-free pancakes made with buckwheat flour and fresh blueberries. Ekadashi-safe, naturally sweetened, and instantly recognizable to Western wellness eaters.",
            cookingTime: "20 mins",
            difficulty: "Easy",
            category: "ekadashi",
            calories: 245,
            servings: 2,
            ingredients: [
                "1 cup buckwheat flour (Bob's Red Mill, widely available)",
                "1 ripe banana, mashed",
                "2 eggs (or 2 flax eggs for vegan: 2 tbsp ground flaxseed + 6 tbsp water)",
                "1/2 cup fresh or frozen blueberries",
                "1/2 cup almond milk (or any milk)",
                "1 tbsp honey or maple syrup",
                "1/4 tsp cardamom powder",
                "1/4 tsp rock salt / Himalayan pink salt",
                "Ghee or coconut oil for the pan"
            ],
            instructions: [
                "If using flax eggs, mix ground flaxseed with water and let sit 5 minutes.",
                "Mash banana in a large bowl until smooth.",
                "Add eggs (or flax eggs), almond milk, and honey. Whisk together.",
                "Stir in buckwheat flour, cardamom, and salt until just combined — do not overmix.",
                "Fold in blueberries gently.",
                "Heat a skillet on medium. Add a little ghee or coconut oil.",
                "Pour 1/4 cup batter per pancake. Cook 2–3 minutes until bubbles form, flip, cook 1 more minute.",
                "Serve with fresh fruit, a drizzle of honey, or coconut yogurt."
            ],
            tags: ["Grain-Free", "Western-Friendly", "Ekadashi-Safe"],
            icon: "🥞"
        ),
        Recipe(
            id: "8",
            name: "Saffron Almond Smoothie Bowl",
            hindiName: "केसर बादाम कटोरा",
            description: "A nourishing Purnima bowl rooted in Ayurvedic medicine — saffron cools Pitta, almonds build ojas, and banana provides natural sustained energy. No cooking required.",
            cookingTime: "10 mins",
            difficulty: "Easy",
            category: "purnima",
            calories: 315,
            servings: 1,
            ingredients: [
                "1 frozen banana (freeze overnight)",
                "1/2 cup unsweetened almond milk",
                "A generous pinch of saffron, soaked in 1 tbsp warm water for 5 minutes",
                "1/4 tsp cardamom powder",
                "1 tbsp raw honey",
                "2 tbsp almond butter (or 10 soaked almonds, blended)",
                "Toppings: sliced banana, pomegranate seeds, crushed pistachios, rose petals (optional)",
                "1 tbsp makhana / fox nuts, roughly crushed (optional, for crunch)"
            ],
            instructions: [
                "Soak saffron strands in 1 tbsp warm water for 5 minutes to bloom.",
                "Blend frozen banana, almond milk, saffron water, cardamom, honey, and almond butter until thick and smooth.",
                "Pour into a bowl — it should be thick enough to hold toppings.",
                "Arrange toppings: banana slices, pomegranate seeds, crushed pistachios.",
                "Crush a few makhana over the top for an Ayurvedic crunch.",
                "Serve immediately. Eat slowly and mindfully — this is a Purnima ritual."
            ],
            tags: ["No-Cook", "Western-Friendly", "Purnima Special"],
            icon: "🥣"
        ),

        // MARK: - Vasanta (Spring) · Kapha-Clearing

        Recipe(
            id: "9",
            name: "Amla Ginger Morning Shot",
            hindiName: "आंवला अदरक शॉट",
            description: "A potent Vasanta cleanse — amla's Vitamin C clears Kapha ama while ginger stokes Agni. Taken on an empty stomach it primes the body for a clean fast. Black pepper is non-negotiable: it activates ginger's piperine by 20×.",
            cookingTime: "5 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 35,
            servings: 1,
            ingredients: [
                "2 tbsp fresh amla juice (or 1 tbsp amla powder + 3 tbsp warm water — Indian grocery stores or Amazon)",
                "1/2 tsp freshly grated ginger",
                "1 tsp raw honey (add after cooling — heat destroys its enzymes)",
                "A pinch of black pepper",
                "2 tbsp warm water"
            ],
            instructions: [
                "If using amla powder, dissolve in 3 tbsp warm water and let sit 2 minutes.",
                "Add grated ginger and black pepper. Stir well.",
                "Let cool slightly before adding honey.",
                "Drink as a single shot on an empty stomach each Vasanta morning.",
                "Follow with a glass of warm water. Wait 20 minutes before eating."
            ],
            tags: ["No-Cook", "Kapha-Clearing", "Spring Detox"],
            icon: "🌿",
            ritu: "vasanta"
        ),
        Recipe(
            id: "10",
            name: "Spring Greens Chaat",
            hindiName: "वसंत चाट",
            description: "Bitter greens are Vasanta's natural medicine — they clear accumulated winter Kapha from the liver and lymph. This bowl bridges the Western salad and Indian chaat tradition with a cumin-lemon dressing that warms Agni without heating Pitta.",
            cookingTime: "15 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 145,
            servings: 2,
            ingredients: [
                "2 cups arugula or dandelion greens (bitterness is the point)",
                "1 medium beet, roasted and thinly sliced",
                "1/2 cup pomegranate seeds",
                "1/4 cup roasted peanuts (or chickpeas for a heartier bowl)",
                "2 tbsp lemon juice",
                "1 tbsp cold-pressed sesame oil or olive oil",
                "1/2 tsp roasted cumin powder",
                "1/4 tsp black salt (kala namak) or Himalayan pink salt",
                "Fresh coriander leaves"
            ],
            instructions: [
                "Whisk lemon juice, oil, cumin powder, and salt into a dressing.",
                "Toss arugula with the dressing until lightly coated.",
                "Arrange beet slices and pomegranate seeds on top.",
                "Scatter roasted peanuts for crunch.",
                "Finish with fresh coriander and an extra pinch of cumin.",
                "Serve immediately — bitter greens wilt quickly once dressed."
            ],
            tags: ["Western-Friendly", "Bitter-Cleanse", "Raw"],
            icon: "🥗",
            ritu: "vasanta"
        ),

        // MARK: - Grishma (Summer) · Pitta-Cooling

        Recipe(
            id: "11",
            name: "Kokum Rose Cooler",
            hindiName: "कोकम गुलाब कूलर",
            description: "Kokum is Ayurveda's premier Pitta-cooling fruit — it reduces body heat and supports digestion under summer's intensity. Combined with rose water, a proven Pitta pacifier, this drink protects your fasting body from the fire within and without.",
            cookingTime: "10 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 65,
            servings: 2,
            ingredients: [
                "6–8 dried kokum pieces (Indian grocery stores or Amazon; substitute 2 tbsp tamarind water)",
                "1.5 cups cold water",
                "2 tsp rose water (Middle Eastern or Indian grocery stores)",
                "1 tbsp mishri / rock candy (or honey — add after cooling)",
                "4 green cardamom pods, lightly crushed",
                "A pinch of black salt",
                "Ice and rose petals to serve"
            ],
            instructions: [
                "Soak kokum in 1.5 cups water for 20 minutes until deep pink-red.",
                "Squeeze and strain the kokum, discarding solids.",
                "Add crushed cardamom pods and steep 5 more minutes. Strain again.",
                "Stir in mishri until dissolved. Add rose water and black salt.",
                "Taste and adjust sweetness.",
                "Serve over ice. Garnish with rose petals.",
                "Best consumed in the late afternoon on a fasting day."
            ],
            tags: ["No-Cook", "Pitta-Cooling", "Summer"],
            icon: "🌹",
            ritu: "grishma"
        ),
        Recipe(
            id: "12",
            name: "Watermelon Mint Chaat",
            hindiName: "तरबूज पुदीना चाट",
            description: "Watermelon is 92% water and naturally sweet — exactly what Ayurveda prescribes for Grishma. The Indian spice treatment transforms a Western picnic staple into a Pitta-pacifying Ayurvedic remedy. Black salt is essential: its sulfur compounds improve electrolyte absorption.",
            cookingTime: "10 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 95,
            servings: 2,
            ingredients: [
                "4 cups seedless watermelon, cubed",
                "1/4 cup fresh mint leaves, torn",
                "1/2 cucumber, thinly sliced",
                "Juice of 1 lime",
                "1/2 tsp roasted cumin powder",
                "1/4 tsp black salt (kala namak)",
                "1 tbsp pomegranate seeds"
            ],
            instructions: [
                "Cube watermelon into bite-sized pieces.",
                "Combine watermelon and cucumber in a wide bowl.",
                "Squeeze lime juice over everything.",
                "Sprinkle cumin and black salt. Toss gently.",
                "Add torn mint leaves and pomegranate seeds.",
                "Serve immediately, chilled. Best eaten before noon for full Pitta benefit."
            ],
            tags: ["No-Cook", "Western-Friendly", "Pitta-Cooling"],
            icon: "🍉",
            ritu: "grishma"
        ),

        // MARK: - Varsha (Monsoon) · Agni-Protective

        Recipe(
            id: "13",
            name: "Moong Dal Khichdi",
            hindiName: "मूंग दाल खिचड़ी",
            description: "Khichdi is Ayurveda's most revered medicine food — complete protein, easily digestible, and tri-doshic. During Varsha, when Agni is weakest, it is the safest and most nourishing fasting re-feed. Ancient texts prescribe it for the sick, the fasting, and those in spiritual practice.",
            cookingTime: "30 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 285,
            servings: 3,
            ingredients: [
                "1/2 cup split moong dal (yellow), washed and soaked 20 minutes",
                "1/2 cup basmati rice, washed",
                "1 tbsp ghee (essential — increases digestibility of lentils)",
                "1 tsp cumin seeds",
                "1/2 tsp turmeric",
                "1/2 tsp ginger, grated",
                "1/4 tsp asafoetida / hing (optional but traditional)",
                "4–5 cups water (final texture should be soft porridge)",
                "Rock salt / sendha namak to taste",
                "Fresh coriander and extra ghee to serve"
            ],
            instructions: [
                "Heat ghee in a pressure cooker or heavy pot.",
                "Add cumin seeds — let them splutter 30 seconds.",
                "Add ginger and hing. Stir 30 seconds.",
                "Add drained moong dal, rice, and turmeric. Stir to coat with ghee.",
                "Add 4 cups water and salt. Pressure cook 3 whistles, or simmer covered 25 minutes until very soft.",
                "The khichdi should be thick porridge consistency — add water if needed.",
                "Mash lightly. Taste and adjust salt.",
                "Serve hot with a generous spoon of ghee and fresh coriander.",
                "Begin with a small bowl to re-feed after a full-day fast."
            ],
            tags: ["Warming", "Vrata-Safe", "Digestive"],
            icon: "🍲",
            ritu: "varsha"
        ),
        Recipe(
            id: "14",
            name: "Turmeric Healing Broth",
            hindiName: "हल्दी उपचार काढ़ा",
            description: "A liquid-fast companion that keeps Agni kindled during Varsha fasting without taxing the digestive system. Turmeric's curcumin is fat-soluble — ghee is non-negotiable. Western gut-health science now validates what Ayurveda prescribed 3,000 years ago.",
            cookingTime: "15 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 55,
            servings: 2,
            ingredients: [
                "3 cups water",
                "1/2 tsp turmeric powder (or 1-inch fresh turmeric, grated)",
                "1/2 inch fresh ginger, sliced thin",
                "1/4 tsp black pepper (activates curcumin absorption by 2000%)",
                "1 tsp ghee",
                "Rock salt to taste",
                "A few fresh curry leaves (optional)",
                "1/4 tsp cumin seeds",
                "A squeeze of lemon (add off heat only)"
            ],
            instructions: [
                "Bring water to a simmer. Add turmeric, ginger, and cumin seeds.",
                "Simmer on low heat 8–10 minutes.",
                "Add black pepper, curry leaves if using, and rock salt.",
                "Remove from heat. Stir in ghee.",
                "Wait 2 minutes, then add lemon juice.",
                "Strain into mugs and sip slowly.",
                "Ideal in the evening during a fasting window — maintains electrolytes and soothes Vata."
            ],
            tags: ["Liquid Fast", "Anti-Inflammatory", "Warming"],
            icon: "🫖",
            ritu: "varsha"
        ),
        Recipe(
            id: "15",
            name: "Cumin-Roasted Vegetable Quinoa Bowl",
            hindiName: "जीरा सब्जी क्विनोआ",
            description: "Quinoa is modern nutrition's gift to Varsha fasting — complete protein, warming when cooked with ghee and cumin, and lighter than wheat. This bowl is instantly familiar to Western wellness eaters while being fully aligned with Ayurvedic Varsha principles of warm, cooked, nourishing food.",
            cookingTime: "30 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 320,
            servings: 2,
            ingredients: [
                "1 cup quinoa, rinsed",
                "1 medium zucchini, diced",
                "1 cup cherry tomatoes, halved",
                "1 medium carrot, sliced",
                "2 tbsp ghee or olive oil",
                "1 tsp cumin seeds",
                "1/2 tsp turmeric",
                "1/2 tsp coriander powder",
                "Rock salt and black pepper to taste",
                "Fresh lemon juice and coriander to serve"
            ],
            instructions: [
                "Preheat oven to 400°F. Toss vegetables with 1 tbsp ghee, salt, turmeric, and coriander powder.",
                "Roast vegetables 20–25 minutes until golden and soft.",
                "Meanwhile, simmer quinoa in 2 cups water 15 minutes, covered.",
                "Heat remaining ghee in a small pan. Bloom cumin seeds 30 seconds.",
                "Fluff quinoa and pour cumin ghee over it. Stir through.",
                "Divide into bowls, top with roasted vegetables.",
                "Finish with lemon juice and fresh coriander.",
                "Serve warm — cold food aggravates Vata during Varsha."
            ],
            tags: ["Western-Friendly", "High-Protein", "Warming"],
            icon: "🥗",
            ritu: "varsha"
        ),

        // MARK: - Sharad (Autumn) · Peak Fasting Season

        Recipe(
            id: "16",
            name: "Chandra Kheer",
            hindiName: "चंद्र खीर",
            description: "On Sharad Purnima — the harvest full moon — this saffron-scented rice pudding is placed under moonlight overnight and consumed at dawn. Ayurveda holds the full moon amplifies Soma (lunar nectar) in milk and white foods. It is said to build immunity for the entire year ahead.",
            cookingTime: "45 mins",
            difficulty: "Medium",
            category: "purnima",
            calories: 295,
            servings: 4,
            ingredients: [
                "1/2 cup short-grain or basmati rice, soaked 30 minutes",
                "1 liter full-fat whole milk",
                "1/2 cup mishri / rock candy or sugar",
                "A generous pinch of saffron soaked in 2 tbsp warm milk for 10 minutes",
                "1/4 tsp cardamom powder",
                "A pinch of white pepper (traditional in some regions)",
                "2 tbsp slivered almonds and pistachios",
                "Edible silver leaf (chandi vark) to garnish — optional",
                "A few drops of rose water at the end"
            ],
            instructions: [
                "Drain soaked rice. Bring milk to a boil in a heavy pan on medium heat.",
                "Add rice. Reduce to low heat — stir frequently to prevent burning.",
                "Simmer 30–35 minutes until rice is dissolved and milk is thick.",
                "Add mishri and bloomed saffron milk. Stir well.",
                "Cook 8–10 more minutes until it coats the back of a spoon.",
                "Remove from heat. Add cardamom, white pepper, and rose water.",
                "Pour into a wide shallow dish. Garnish with nuts and silver leaf.",
                "On Sharad Purnima: place uncovered under direct moonlight from dusk to dawn. Consume at sunrise."
            ],
            tags: ["Purnima Special", "Sharad Ritual", "Sacred"],
            icon: "🌕",
            ritu: "sharad"
        ),
        Recipe(
            id: "17",
            name: "Spiced Apple Cardamom Compote",
            hindiName: "सेब इलायची कम्पोट",
            description: "Ayurveda considers raw apple hard to digest — but cooked apple with ghee and warming spices becomes deeply nourishing for Sharad's Pitta-releasing season. This recipe sits comfortably on a Western brunch table and as a fasting re-feed food.",
            cookingTime: "20 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 185,
            servings: 2,
            ingredients: [
                "3 medium apples (any variety), peeled and diced small",
                "1 tbsp ghee",
                "1/2 tsp cardamom powder",
                "1/4 tsp cinnamon",
                "A pinch of saffron (optional)",
                "1 tbsp jaggery or maple syrup",
                "2 tbsp raisins",
                "1/4 cup water",
                "Slivered almonds and a drizzle of honey to garnish"
            ],
            instructions: [
                "Heat ghee in a small pan over medium heat.",
                "Add diced apples and stir to coat with ghee.",
                "Add water, cover, and cook 8 minutes until apples begin to soften.",
                "Remove lid. Add cardamom, cinnamon, saffron, jaggery, and raisins.",
                "Stir gently and cook 5 more minutes until compote-like but not mushy.",
                "Serve warm. Top with slivered almonds and a drizzle of honey.",
                "Excellent as a fast-breaking meal or alongside buckwheat pancakes."
            ],
            tags: ["Western-Friendly", "Pitta-Balancing", "Autumn"],
            icon: "🍎",
            ritu: "sharad"
        ),
        Recipe(
            id: "18",
            name: "Panchamrit",
            hindiName: "पंचामृत",
            description: "The five nectars — consumed after puja as a divine tonic. Milk builds ojas, curd improves gut flora, honey is antimicrobial, ghee lubricates tissues, and sugar provides Pitta-cooling sweetness. Sharad is the season when the body absorbs its benefits most deeply.",
            cookingTime: "5 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 145,
            servings: 2,
            ingredients: [
                "1/4 cup full-fat milk (room temperature, not cold)",
                "2 tbsp plain curd / Greek yogurt (fresh)",
                "1 tbsp raw honey (add last — never heat honey)",
                "1 tsp ghee",
                "1 tsp mishri / raw cane sugar",
                "A pinch of cardamom"
            ],
            instructions: [
                "Ensure all ingredients are at room temperature.",
                "In a clean copper, silver, or glass vessel, combine milk and curd.",
                "Add ghee and stir gently.",
                "Add mishri and stir until dissolved.",
                "Finally add honey — it should always be the last addition, never heated.",
                "Add cardamom and stir with a clean spoon.",
                "Traditionally taken at dawn after a fast or puja, on an empty stomach."
            ],
            tags: ["Sacred", "No-Cook", "Ritual"],
            icon: "🫙",
            ritu: "sharad"
        ),

        // MARK: - Hemanta (Pre-Winter) · Ojas-Building

        Recipe(
            id: "19",
            name: "Golden Milk Oatmeal",
            hindiName: "हल्दी दूध दलिया",
            description: "Ayurvedic haldi doodh meets the Western oatmeal bowl. Steel-cut oats build Ojas (vital essence) in Hemanta when eaten warm with ghee and turmeric. This is your grandparents' haldi doodh before bed — and your morning bowl before a fast. Two traditions, one bowl.",
            cookingTime: "20 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 380,
            servings: 1,
            ingredients: [
                "1/2 cup steel-cut oats (or rolled oats for a quick version)",
                "1.5 cups whole milk or oat milk",
                "1/2 cup water",
                "1/2 tsp turmeric",
                "1/4 tsp ginger powder",
                "1/4 tsp cinnamon",
                "A pinch of black pepper",
                "1 tsp ghee",
                "2 Medjool dates, pitted and chopped",
                "1 tbsp almond butter or slivered almonds",
                "A drizzle of honey and pinch of cardamom to finish"
            ],
            instructions: [
                "Combine oats, milk, and water in a small saucepan.",
                "Bring to a gentle simmer over medium heat.",
                "Add turmeric, ginger, cinnamon, and black pepper.",
                "Stir frequently for 15–20 minutes (steel-cut) or 5 minutes (rolled oats).",
                "When thick and creamy, remove from heat. Stir in ghee.",
                "Pour into a bowl. Top with chopped dates and almond butter.",
                "Drizzle honey and finish with cardamom.",
                "Eat hot — cold oats violate the Hemanta principle of warmth."
            ],
            tags: ["Western-Friendly", "Ojas-Building", "Warming"],
            icon: "🥣",
            ritu: "hemanta"
        ),
        Recipe(
            id: "20",
            name: "Panjiri Energy Bites",
            hindiName: "पंजीरी बॉल्स",
            description: "Panjiri is North India's ancient post-fast re-feed — whole wheat flour roasted in ghee with nuts, seeds, and gond (edible gum resin) that generates deep internal heat. In Hemanta, these bites rapidly restore strength after fasting. Think of them as Ayurveda's original protein ball.",
            cookingTime: "25 mins",
            difficulty: "Medium",
            category: "seasonal",
            calories: 160,
            servings: 12,
            ingredients: [
                "1 cup whole wheat flour (or almond flour for a vrat-friendly version)",
                "4 tbsp ghee — generous, this is medicine not a diet food",
                "2 tbsp gond / edible gum crystals (Indian grocery; substitute extra nuts if unavailable)",
                "1/4 cup jaggery powder or coconut sugar",
                "3 tbsp mixed nuts: almonds, cashews, walnuts — roughly chopped",
                "2 tbsp white sesame seeds",
                "2 tbsp desiccated coconut",
                "1/2 tsp cardamom powder",
                "1/4 tsp dry ginger (sunthi) powder"
            ],
            instructions: [
                "If using gond: heat 1 tbsp ghee, fry gond crystals 10–15 seconds until puffed. Remove and crush when cool.",
                "In the same pan, roast flour in remaining ghee on low heat 12–15 minutes until golden and fragrant. Stir constantly.",
                "Add nuts and sesame seeds. Roast together 3–4 more minutes.",
                "Remove from heat. Add desiccated coconut, cardamom, ginger, and crushed gond.",
                "Add jaggery while mixture is warm and mix thoroughly.",
                "When cool enough to handle, grease palms with ghee and roll into balls.",
                "Store airtight at room temperature for up to 2 weeks.",
                "Eat 1–2 bites to break a fast or as morning fuel on cold Hemanta days."
            ],
            tags: ["Traditional", "Energy-Dense", "Pre-Winter"],
            icon: "🟤",
            ritu: "hemanta"
        ),

        // MARK: - Shishira (Winter) · Warming + Kapha-Pacifying

        Recipe(
            id: "21",
            name: "Til Gur Ladoo",
            hindiName: "तिल गुड़ लड्डू",
            description: "Sesame seeds generate internal heat and strengthen bones — jaggery purifies blood and provides long-burning energy. Together they are Shishira's most sacred food and the centerpiece of Makar Sankranti. Three ingredients, 5,000 years of Ayurvedic winter wisdom in a single bite.",
            cookingTime: "20 mins",
            difficulty: "Medium",
            category: "seasonal",
            calories: 125,
            servings: 16,
            ingredients: [
                "2 cups white sesame seeds (til)",
                "3/4 cup jaggery, crumbled or grated (pure cane jaggery)",
                "1 tbsp ghee",
                "1/4 tsp cardamom powder",
                "2 tbsp roasted peanuts, crushed (optional, adds crunch)"
            ],
            instructions: [
                "Dry roast sesame seeds in a pan on medium-low heat 5–7 minutes until light golden and fragrant. Stir constantly — they burn quickly.",
                "Remove and let cool completely.",
                "In the same pan, heat ghee and add crumbled jaggery. Stir on low heat until melted (2–3 minutes). Don't overcook.",
                "Quickly add roasted sesame (and peanuts if using) to the jaggery. Mix rapidly.",
                "Add cardamom. Stir to combine — the mixture firms up as it cools.",
                "While still warm, grease palms with ghee and shape into balls quickly.",
                "Cool completely on parchment before storing.",
                "Consume 1–2 ladoos in the morning during Shishira for sustained body warmth."
            ],
            tags: ["Makar Sankranti", "3 Ingredients", "Warming"],
            icon: "⚪",
            ritu: "shishira"
        ),
        Recipe(
            id: "22",
            name: "Spiced Sweet Potato Soup",
            hindiName: "मसाला शकरकंदी सूप",
            description: "Sweet potato is Shishira's ideal root — warming, grounding, and Kapha-pacifying when spiced with ginger and cumin. Coconut milk adds Ojas-building fat without heating Pitta. Fasting-safe, Whole30-compatible, and deeply satisfying for the Western-Indian household.",
            cookingTime: "30 mins",
            difficulty: "Easy",
            category: "seasonal",
            calories: 245,
            servings: 3,
            ingredients: [
                "3 medium sweet potatoes, peeled and cubed",
                "1 can (14 oz) full-fat coconut milk",
                "2 cups vegetable broth or water",
                "1 tbsp ghee or coconut oil",
                "1 tsp cumin seeds",
                "1/2 tsp turmeric",
                "1/2 tsp coriander powder",
                "1/2 tsp ginger powder (or 1 inch fresh ginger, grated)",
                "Rock salt and black pepper to taste",
                "Fresh coriander and coconut cream swirl to garnish"
            ],
            instructions: [
                "Heat ghee in a large pot. Add cumin seeds and let bloom 30 seconds.",
                "Add sweet potato cubes and stir to coat.",
                "Add turmeric, coriander, and ginger. Stir 1 minute.",
                "Pour in broth. Bring to a boil, then simmer 15–18 minutes until sweet potato is completely soft.",
                "Add coconut milk. Stir well and simmer 5 more minutes.",
                "Blend with an immersion blender until completely smooth.",
                "Season with rock salt and black pepper.",
                "Serve hot. Garnish with a coconut cream swirl and fresh coriander.",
                "Excellent for breaking a Shishira fast — warming yet gentle on Agni."
            ],
            tags: ["Western-Friendly", "Vrata-Safe", "Warming"],
            icon: "🍠",
            ritu: "shishira"
        )
    ]
}
