#class_name Events
extends Node

var map: MapEvents = MapEvents.new()

class MapEvents:
	signal opened(is_opened: bool)
