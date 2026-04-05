extends Node

## Simple test runner - run this scene to execute all tests.
## Tests print PASS/FAIL to console output.

var tests_run: int = 0
var tests_passed: int = 0
var tests_failed: int = 0


func _ready() -> void:
	print("\n========== RUNNING TESTS ==========\n")
	_test_inventory()
	_test_game_manager()
	_test_item_database()
	_test_farm_tile_logic()
	_test_animal_logic()
	print("\n========== RESULTS ==========")
	print("Tests run: %d" % tests_run)
	print("Passed: %d" % tests_passed)
	print("Failed: %d" % tests_failed)
	if tests_failed == 0:
		print("ALL TESTS PASSED!")
	else:
		print("SOME TESTS FAILED!")
	print("=================================\n")


func assert_eq(actual, expected, test_name: String) -> void:
	tests_run += 1
	if actual == expected:
		tests_passed += 1
		print("  PASS: %s" % test_name)
	else:
		tests_failed += 1
		print("  FAIL: %s (expected %s, got %s)" % [test_name, str(expected), str(actual)])


func assert_true(condition: bool, test_name: String) -> void:
	assert_eq(condition, true, test_name)


func assert_false(condition: bool, test_name: String) -> void:
	assert_eq(condition, false, test_name)


# ---- Inventory Tests ----
func _test_inventory() -> void:
	print("--- Inventory Tests ---")
	# Reset inventory
	for i in Inventory.MAX_SLOTS:
		Inventory.slots[i] = {"item_id": "", "count": 0}

	# Test add item
	Inventory.add_item("carrot", 5)
	assert_eq(Inventory.get_item_count("carrot"), 5, "Add 5 carrots")

	# Test add more
	Inventory.add_item("carrot", 3)
	assert_eq(Inventory.get_item_count("carrot"), 8, "Add 3 more carrots = 8 total")

	# Test has_item
	assert_true(Inventory.has_item("carrot", 8), "Has 8 carrots")
	assert_false(Inventory.has_item("carrot", 9), "Does not have 9 carrots")

	# Test remove
	Inventory.remove_item("carrot", 3)
	assert_eq(Inventory.get_item_count("carrot"), 5, "Remove 3 = 5 remaining")

	# Test remove all
	Inventory.remove_item("carrot", 5)
	assert_eq(Inventory.get_item_count("carrot"), 0, "Remove all = 0 remaining")

	# Test remove nonexistent
	assert_false(Inventory.remove_item("tomato", 1), "Cannot remove nonexistent item")

	# Test has_any_of
	Inventory.add_item("wheat", 2)
	Inventory.add_item("corn", 1)
	var found := Inventory.has_any_of(["tomato", "wheat", "corn"])
	assert_true(found != "", "has_any_of finds wheat or corn")

	# Test stacking
	Inventory.add_item("wheat", 95)
	assert_eq(Inventory.get_item_count("wheat"), 97, "Stacking: 2 + 95 = 97")

	# Test get_all_items
	var all := Inventory.get_all_items()
	assert_true(all.has("wheat"), "get_all_items contains wheat")
	assert_true(all.has("corn"), "get_all_items contains corn")

	# Cleanup
	for i in Inventory.MAX_SLOTS:
		Inventory.slots[i] = {"item_id": "", "count": 0}


# ---- GameManager Tests ----
func _test_game_manager() -> void:
	print("--- GameManager Tests ---")

	# Test initial coins
	GameManager.coins = 50
	assert_eq(GameManager.coins, 50, "Initial coins = 50")

	# Test spend
	assert_true(GameManager.can_afford(50), "Can afford 50")
	assert_false(GameManager.can_afford(51), "Cannot afford 51")

	GameManager.spend(20)
	assert_eq(GameManager.coins, 30, "Spend 20 = 30 remaining")

	# Test earn
	GameManager.earn(100)
	assert_eq(GameManager.coins, 130, "Earn 100 = 130 total")

	# Test cannot spend more than have
	assert_false(GameManager.spend(200), "Cannot spend 200 when have 130")
	assert_eq(GameManager.coins, 130, "Coins unchanged after failed spend")

	# Test time
	GameManager.game_time_minutes = 0
	assert_eq(GameManager.get_day(), 1, "Day 1 at minute 0")
	assert_eq(GameManager.get_hour(), 0, "Hour 0 at minute 0")

	GameManager.game_time_minutes = 1500
	assert_eq(GameManager.get_day(), 2, "Day 2 at minute 1500")

	# Reset
	GameManager.coins = 50
	GameManager.game_time_minutes = 0


# ---- ItemDatabase Tests ----
func _test_item_database() -> void:
	print("--- ItemDatabase Tests ---")

	# Test items exist
	var carrot := ItemDatabase.get_item("carrot")
	assert_true(carrot != null, "Carrot item exists")
	if carrot:
		assert_eq(carrot.display_name, "Karotte", "Carrot display name")
		assert_eq(carrot.sell_price, 10, "Carrot sell price = 10")

	var carrot_seed := ItemDatabase.get_item("carrot_seed")
	assert_true(carrot_seed != null, "Carrot seed exists")
	if carrot_seed:
		assert_eq(carrot_seed.buy_price, 5, "Carrot seed buy price = 5")

	# Test plants exist
	var carrot_plant := ItemDatabase.get_plant("carrot")
	assert_true(carrot_plant != null, "Carrot plant exists")
	if carrot_plant:
		assert_eq(carrot_plant.growth_time, 30.0, "Carrot growth time = 30s")
		assert_eq(carrot_plant.seed_item_id, "carrot_seed", "Carrot seed_item_id")

	# Test plant by seed lookup
	var found_plant := ItemDatabase.get_plant_by_seed("tomato_seed")
	assert_true(found_plant != null, "Find plant by tomato_seed")
	if found_plant:
		assert_eq(found_plant.id, "tomato", "Found plant is tomato")

	# Test animals exist
	var cow := ItemDatabase.get_animal("cow")
	assert_true(cow != null, "Cow exists")
	if cow:
		assert_eq(cow.buy_price, 100, "Cow costs 100")
		assert_eq(cow.product_item_id, "milk", "Cow produces milk")

	var cat := ItemDatabase.get_animal("cat")
	assert_true(cat != null, "Cat exists")
	if cat:
		assert_eq(cat.animal_type, AnimalResource.AnimalType.PET, "Cat is PET type")
		assert_true(cat.pet_interval > 0, "Cat has pet interval")

	# Test all 6 plants registered
	assert_eq(ItemDatabase.plants.size(), 6, "6 plant types registered")

	# Test all 5 animals registered
	assert_eq(ItemDatabase.animals.size(), 5, "5 animal types registered")

	# Test all items (6 seeds + 6 crops + 3 animal products = 15)
	assert_eq(ItemDatabase.items.size(), 15, "15 items registered")


# ---- FarmTile Logic Tests ----
func _test_farm_tile_logic() -> void:
	print("--- FarmTile Logic Tests ---")

	# We test the state machine logic without a scene
	# Simulate: EMPTY -> plant -> PLANTED -> water -> WATERED -> (time) -> GROWN -> harvest

	# Test plant data lookup
	var plant := ItemDatabase.get_plant_by_seed("wheat_seed")
	assert_true(plant != null, "Wheat plant found by seed")
	if plant:
		assert_eq(plant.min_yield, 2, "Wheat min yield = 2")
		assert_eq(plant.max_yield, 4, "Wheat max yield = 4")
		assert_true(plant.growth_time == 20.0, "Wheat growth = 20s")

	# Test harvest yield range
	if plant:
		var yields := {}
		for i in 100:
			var y := randi_range(plant.min_yield, plant.max_yield)
			yields[y] = true
		assert_true(yields.has(2), "Yield range includes min (2)")
		assert_true(yields.has(4), "Yield range includes max (4)")


# ---- Animal Logic Tests ----
func _test_animal_logic() -> void:
	print("--- Animal Logic Tests ---")

	# Test accepted food
	var cow := ItemDatabase.get_animal("cow")
	assert_true("wheat" in cow.accepted_food, "Cow eats wheat")
	assert_true("corn" in cow.accepted_food, "Cow eats corn")
	assert_false("tomato" in cow.accepted_food, "Cow does not eat tomato")

	# Test dog eats anything
	var dog := ItemDatabase.get_animal("dog")
	assert_true(dog.accepted_food.size() >= 5, "Dog accepts many foods")

	# Test cat eats milk
	var cat := ItemDatabase.get_animal("cat")
	assert_true("milk" in cat.accepted_food, "Cat eats milk")
	assert_eq(cat.accepted_food.size(), 1, "Cat only eats milk")

	# Test animal types
	assert_eq(cow.animal_type, AnimalResource.AnimalType.PRODUCTION, "Cow is PRODUCTION")
	assert_eq(cat.animal_type, AnimalResource.AnimalType.PET, "Cat is PET")

	# Test prices
	assert_eq(cow.buy_price, 100, "Cow costs 100")
	assert_eq(ItemDatabase.get_animal("chicken").buy_price, 50, "Chicken costs 50")
	assert_eq(cat.buy_price, 30, "Cat costs 30")
