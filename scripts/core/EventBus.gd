# EventBus
extends Node

@export var debug_enabled: bool = true

func _debug(msg: String) -> void:
	if debug_enabled:
		print_rich("[color=cyan][EventBus][/color] ", msg)

var _event_metadata:Dictionary = {}

## 推送事件
func push_event(event_name: String, payload: Variant = [], sender:Object = null) -> void:
	if not payload is Array:
		payload = [payload]
	
	_debug("push_event -> %s %s" % [event_name, payload])
	
	if not has_signal(event_name) or get_signal_connection_list(event_name).is_empty():
		_debug("no such signal: %s" % event_name)
		return

	if _event_metadata[event_name] != sender:
		_debug("The sender %s is not in need" % sender.name)
		return

	for conn in get_signal_connection_list(event_name):
		var cb: Callable = conn["callable"]
		if cb.is_valid() and is_instance_valid(cb.get_object()):
			_debug("call %s.%s" % [ cb.get_object().name,  cb.get_method() ])
			cb.callv(payload)

## 订阅事件
func subscribe(event_name: String, callback: Callable, allowed_sender:Object = null) -> void:
	if not has_signal(event_name):
		add_user_signal(event_name)
		_debug("create signal: %s" % event_name)

	# 防止重复订阅
	for conn in get_signal_connection_list(event_name):
		if conn["callable"] == callback:
			_debug("already subscribed: %s" % event_name)
			return

	connect(event_name, callback)
	
	_event_metadata[event_name]=allowed_sender
	
	_debug("subscribe %s -> %s.%s" % [
		event_name,
		callback.get_object().name,
		callback.get_method()
	])

## 取消订阅
func unsubscribe(event_name: String, callback: Callable) -> void:
	if not has_signal(event_name):
		return

	if is_connected(event_name, callback):
		disconnect(event_name, callback)
		
		_debug("unsubscribe %s -> %s.%s" % [  event_name, callback.get_object().name, callback.get_method()  ])
