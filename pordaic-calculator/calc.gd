extends Node2D

@export var button_container: GridContainer
@export var calc_label: Label
@export var result_label: Label
@export var audio_stream_player: AudioStreamPlayer2D
@export var rich_calc_label: RichTextLabel
@export var color_button: Button

enum Sig {POSITIVE, PLECCATIVE, NEGATIVE, ERROR}
const number_chars: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", ".", "-", "+", "|"]


# string displayed on the calculator's "screen"
var displayed_string = ""

var previous_displayed_strings: Array[String] = []

func _ready() -> void:
	audio_stream_player.stream = preload("res://assets/heavy_keypress.wav")

func _process(_delta: float) -> void:
	calc_label.text = displayed_string
	
	# is this implementation pure poo? the answer is pleccative 1.
	var colored_displayed_string = "";
	for charac in displayed_string:
		#if number_chars.has(charac):
		#	rich_calc_label.text += "[color=]"
		if ["#", "*", "/", "^"].has(charac):
			colored_displayed_string += "[color=fff8ab]"
			colored_displayed_string += charac
			colored_displayed_string += "[/color]"
		elif ["+", "-", "|"].has(charac):
			colored_displayed_string += "[color=ffbd80]"
			colored_displayed_string += charac
			colored_displayed_string += "[/color]"
		elif ["(", ")"].has(charac):
			colored_displayed_string += "[color=c0ffb8]"
			colored_displayed_string += charac
			colored_displayed_string += "[/color]"
		else:
			colored_displayed_string += charac
	
	rich_calc_label.text = colored_displayed_string
	
	
	result_label.text = ""
	if len(displayed_string) > 0:
		result_label.text = "= "
		result_label.text += calculate_expression(displayed_string)
	for child: Button in button_container.get_children():
		
		if child.button_pressed:
			print("press")
			child.button_pressed = false
			# workaround for android devices.
			child.release_focus()
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			child.mouse_filter = Control.MOUSE_FILTER_STOP
			
			# animation
			# is this stupid? yes. do i care? uhhhhhhh no
			var thread: Thread = Thread.new()
			thread.start(animate_button.bind(child))
			
			# play silly sound
			audio_stream_player.play()
			var index = child.get_index() # from 0 to 24
			var index_normalized: float = float(index) / 24.0 # from 0 to 1
			var index_normalized_centered = index_normalized - 0.5 # from -0.5 to 0.5
			#var rng = RandomNumberGenerator.new()
			#var random_pitch = rng.randf_range(0.9, 1.1)
			var pitch = 1.0 + 0.1 * index_normalized_centered
			audio_stream_player.pitch_scale = pitch
			
			# if error is displayed, remove it.
			if displayed_string == "error":
				displayed_string = ""
			
			var button_char = child.name.replace("Button", "")
			if button_char == "=":
				if len(displayed_string) > 0:
					previous_displayed_strings.append(displayed_string)
					displayed_string = calculate_expression(displayed_string)
				else:
					displayed_string = ""
			# add the inputted character to the string.
			elif button_char == "dot":
				displayed_string += "."
			elif button_char == "div":
				displayed_string += " / "
			elif button_char == "^":
				displayed_string += " ^ "
			elif button_char == "#":
				displayed_string += " # "
			elif button_char == "*":
				displayed_string += " * "
			elif button_char == "CA":
				displayed_string = ""
			elif button_char == "undo":
				if len(previous_displayed_strings) > 0:
					# last one
					displayed_string = previous_displayed_strings[-1]
					previous_displayed_strings.remove_at(len(previous_displayed_strings)-1)
				else:
					displayed_string = ""
			elif button_char == "CE":
				if len(displayed_string) > 0:
					if displayed_string[-1] == " ":
						displayed_string = displayed_string.left(displayed_string.length() -2)
					displayed_string = displayed_string.left(displayed_string.length() -1)
			else:
				displayed_string += button_char


# parses a pordaic mathematical expression and calculates it
func calculate_expression(expression: String) -> String:
	# tokenize
	expression = expression.remove_chars(" ")
	var token_list: Array[String] = [""]
	# iterate through characters
	for charac in expression:
		# if it's part of a number
		if number_chars.has(charac):
			token_list[-1] += charac
		# if it's not a number
		else:
			token_list.append(charac)
			token_list.append("")
			
	# remove all artefacts from our shitty tokenizer
	while token_list.has(""):
		token_list.erase("")
	# list is now tokenized
	
	# safety check
	# arguably no longer necessary
	var open_bracket_count = 0
	var closed_bracket_count = 0
	for element in token_list:
		if element == "(":
			open_bracket_count += 1
		elif element == ")":
			closed_bracket_count += 1
	if open_bracket_count != closed_bracket_count:
		return "error"
	
	# recursively calculate the result.
	var result = recursive_parse(token_list)
	var result_as_pnum = parse_pordaic_string(result[0])
	if result_as_pnum[0] == Sig.ERROR:
		return "error"
	# integers always display with ".0" at the end...
	result[0] = result[0].trim_suffix(".0")
	return result[0]



# recursively parses and calculates the result of a tokenized
# pordaic mathematical expression.

# look for the first open bracket until none are left.
	# find its closing bracket, and call self on the expression within.
		# this returns a number
		# update the list.
# in order, look for a pordiplications until none are left
	# calculate the pordiplications.
# in order, look for porditions until none are left
	# calculate the pordition
func recursive_parse(list: Array[String]) -> Array[String]:
	
	# handle brackets
	
	while list.has("("):
		var opening_bracket_index: int = -1 #-1 marks unset value
		var closing_bracket_index: int = -1 #-1 marks unset value
		var bracket_depth_counter = 0
		for index in len(list):
			var element = list[index]
			# if we encounter the first open bracket (index is unset)
			if element == "(" and opening_bracket_index == -1:
				opening_bracket_index = index
			# if we encounter an open bracket
			if element == "(":
				bracket_depth_counter += 1
			
			if element == ")":
				bracket_depth_counter -= 1
				if bracket_depth_counter == 0:
					# we have found our closing bracket
					closing_bracket_index = index
					break
					
		if opening_bracket_index == -1 or closing_bracket_index == -1:
			return ["error"]
		
		# get the new list of the tokenized expression that is inside the brackets
		var inner_list = list.slice(opening_bracket_index+1, closing_bracket_index)
		#print("inside bracket: ", inner_list)
		
		var parsed_inner_list = recursive_parse(inner_list)
		
		# remove everything that has been parsed.
		for _a in range(0, closing_bracket_index - opening_bracket_index + 1):
			list.remove_at(opening_bracket_index)
		
		# insert what has been recursively found.
		parsed_inner_list.reverse()
		for element in parsed_inner_list:
			list.insert(opening_bracket_index, element)



	# handle pordpower (exponentiation)
	
	while list.has("^"):
		# find a "^"
		var pordpower_index = -1
		for index in len(list):
			var element = list[index]
			# we found a pordpower
			if element == "^":
				# this is an error.
				if index == 0 or index == len(list)-1:
					return ["error"]
					
				pordpower_index = index
				break
		
		var num_1_token = list[pordpower_index-1]
		var num_2_token = list[pordpower_index+1]
		
		# our pordaic numbers to pordpower.
		var num_1 = parse_pordaic_string(num_1_token)
		var num_2 = parse_pordaic_string(num_2_token)
		
		if num_1[0] == Sig.ERROR or num_2[0] == Sig.ERROR:
			return ["error"]
		
		# calculate absolute value

		var absolute_value = 0.0
		var sign_1 = num_1[0]
		var sign_2 = num_2[0]

		if sign_1 == sign_2:
			absolute_value = num_1[1] ** num_2[1]
			
		if sign_1 == Sig.POSITIVE and sign_2 == Sig.NEGATIVE:
			absolute_value = 1.0 / (num_1[1] ** num_2[1])
		if sign_1 == Sig.POSITIVE and sign_2 == Sig.PLECCATIVE:
			absolute_value = num_2[1] ** num_1[1]
		if sign_1 == Sig.NEGATIVE and sign_2 == Sig.POSITIVE:
			absolute_value = num_2[1] ** num_1[1]
		if sign_1 == Sig.NEGATIVE and sign_2 == Sig.PLECCATIVE:
			absolute_value = 1.0 / (num_1[1] ** num_2[1])
		if sign_1 == Sig.PLECCATIVE and sign_2 == Sig.POSITIVE:
			absolute_value = 1.0 / (num_1[1] ** num_2[1])
		if sign_1 == Sig.PLECCATIVE and sign_2 == Sig.NEGATIVE:
			absolute_value = num_2[1] ** num_1[1]
		
		# calculate sign
		var num_sign: Sig
		
		if num_1[0] == num_2[0]:
			# if the two signs are the same...
			num_sign = num_1[0]
		else:
			# if the two signs are different...
			# assign the third sign
			num_sign = 0 as Sig
			while num_sign == num_1[0] or num_sign == num_2[0]:
				# find the third sign by incrementing until we are
				# equal to neither of the two signs.
				num_sign = (num_sign as int + 1) as Sig
		
		# if a zero is involved
		
		# if the base is zero
		if num_1[1] == 0.0:
			# the result should always be 0.
			absolute_value = 0.0
			num_sign = Sig.POSITIVE
		# if the exponent is zero
		if num_2[1] == 0.0:
			# the result should always be 1
			absolute_value = 1.0
			num_sign = num_1[0]
			# however do make the sign positive if it's 0^0
			if num_1[1] == 0.0: num_sign = Sig.POSITIVE
		
		var resulting_num_as_str: String = sig_to_str(num_sign) + str(absolute_value)
		
		# remove the pordpower from the list
		for _x in 3: list.remove_at(pordpower_index-1)
		
		# insert the new value
		list.insert(pordpower_index-1, resulting_num_as_str)



	# handle pordiplication (multiplication)
	
	while list.has("*") or list.has("/"):
		# find a "*"
		var pordiplication_index = -1
		for index in len(list):
			var element = list[index]
			# we found a pordiplication
			if element == "*" or element == "/":
					# this is an error.
				if index == 0 or index == len(list)-1:
					return ["error"]
					
				pordiplication_index = index
				break
		
		var num_1_token = list[pordiplication_index-1]
		var num_2_token = list[pordiplication_index+1]
		
		# our pordaic numbers to pordiply.
		var num_1 = parse_pordaic_string(num_1_token)
		var num_2 = parse_pordaic_string(num_2_token)
		
		if num_1[0] == Sig.ERROR or num_2[0] == Sig.ERROR:
			return ["error"]
		
		# calculate absolute value
		# if this is a division, invert the second number
		if list[pordiplication_index] == "/":
			# invert
			num_2[1] = 1.0 / num_2[1]
		var absolute_value = num_1[1] * num_2[1]
		
		# calculate sign
		var num_sign: Sig
		
		if num_1[0] == num_2[0]:
			# if the two signs are the same...
			num_sign = num_1[0]
		else:
			# if the two signs are different...
			# assign the third sign
			num_sign = 0 as Sig
			while num_sign == num_1[0] or num_sign == num_2[0]:
				# find the third sign by incrementing until we are
				# equal to neither of the two signs.
				num_sign = (num_sign as int + 1) as Sig
		
		# if a zero is involved
		if num_1[1] == 0.0 or num_2[1] == 0.0:
			num_sign = Sig.POSITIVE
		
		var resulting_num_as_str: String = sig_to_str(num_sign) + str(absolute_value)
		#print("pordiplied number: ", resulting_num_as_str)
		
		# remove the pordiplication from the list
		for _x in 3: list.remove_at(pordiplication_index-1)
		
		# insert the new value
		list.insert(pordiplication_index-1, resulting_num_as_str)
		
		
	# handle pordition (addition)
	
	# find a "+"
	while list.has("#"):
		var pordition_index = -1
		for index in len(list):
			var element = list[index]
			# we found a pordiplication
			if element == "#":
					# this is an error.
				if index == 0 or index == len(list)-1:
					return ["error"]
					
				pordition_index = index
				break


		var num_1_token = list[pordition_index-1]
		var num_2_token = list[pordition_index+1]
		
		# our pordaic numbers to porditionnate.
		var num_1 = parse_pordaic_string(num_1_token)
		var num_2 = parse_pordaic_string(num_2_token)
		
		# calculate sign
		if num_1[0] == Sig.ERROR or num_2[0] == Sig.ERROR:
			return ["error"]
		
		var num_sign: Sig
		
		if num_1[0] == num_2[0]:
			# if the two signs are the same...
			num_sign = num_1[0]
		else:
			# if the two signs are different...
			# assign the third sign
			num_sign = 0 as Sig
			while num_sign == num_1[0] or num_sign == num_2[0]:
				# find the third sign by incrementing until we are
				# equal to neither of the two signs.
				num_sign = (num_sign as int + 1) as Sig
				
		# handle zero cases
		if num_1[1] == 0.0:
			num_sign = num_2[0]
		elif num_2[1] == 0.0:
			num_sign = num_1[0]
				
		# calculate absolute value
		var absolute_value: float = 0.0
		var sign_1 = num_1[0]
		var sign_2 = num_2[0]
		
		# same-sign: do addition
		if sign_1 == sign_2:
			absolute_value = num_1[1] + num_2[1]
			
		if sign_1 == Sig.POSITIVE and sign_2 == Sig.NEGATIVE:
			absolute_value = abs(num_1[1] - num_2[1])
		if sign_1 == Sig.POSITIVE and sign_2 == Sig.PLECCATIVE:
			absolute_value = num_1[1] + num_2[1]
		if sign_1 == Sig.NEGATIVE and sign_2 == Sig.POSITIVE:
			absolute_value = num_1[1] + num_2[1]
		if sign_1 == Sig.NEGATIVE and sign_2 == Sig.PLECCATIVE:
			absolute_value = abs(num_1[1] - num_2[1])
		if sign_1 == Sig.PLECCATIVE and sign_2 == Sig.POSITIVE:
			absolute_value = abs(num_1[1] - num_2[1])
		if sign_1 == Sig.PLECCATIVE and sign_2 == Sig.NEGATIVE:
			absolute_value = num_1[1] + num_2[1]

		
		var string_result: String = sig_to_str(num_sign) + str(absolute_value)
		
		# remove the pordiplication from the list
		for _x in 3: list.remove_at(pordition_index-1)
		
		# insert the new value
		list.insert(pordition_index-1, string_result)
	
	return list



# returns an array containing a sign (sig(x)) and a float (abs(x))
func parse_pordaic_string(string_input: String) -> Array:
	var num_sign: Sig
	var digits: Array[String] = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
	
	if string_input[0] == "+":
		num_sign = Sig.POSITIVE
		string_input = string_input.substr(1)
	elif string_input[0] == "-":
		num_sign = Sig.NEGATIVE
		string_input = string_input.substr(1)
	elif string_input[0] == "|":
		num_sign = Sig.PLECCATIVE
		string_input = string_input.substr(1)
	elif digits.has(string_input[0]):
		num_sign = Sig.POSITIVE
	else:
		num_sign = Sig.ERROR
	
	if string_input.is_valid_float():
		return [num_sign, string_input.to_float()]
	else:
		return [Sig.ERROR, 1.0]


func sig_to_str(num_sign: Sig) -> String:
	if num_sign == Sig.POSITIVE: return "+"
	if num_sign == Sig.NEGATIVE: return "-"
	if num_sign == Sig.PLECCATIVE: return "|"
	else: return "ERROR"


func animate_button(button: Button):
	var previous_color: Color = Color8(1.0, 1.0, 1.0, 1.0)
	button.call_deferred("add_theme_color_override", "icon_normal_color", Color8(0.2, 0.2, 0.2, 1.0))
	await get_tree().create_timer(0.3).timeout
	button.call_deferred("remove_theme_color_override","icon_normal_color")




func _on_color_button_toggled(toggled_on: bool) -> void:
	calc_label.visible = !toggled_on
	rich_calc_label.visible = toggled_on
	
	# workaround for android devices.
	color_button.release_focus()
	color_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	color_button.mouse_filter = Control.MOUSE_FILTER_STOP
