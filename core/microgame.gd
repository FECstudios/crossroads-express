class_name Microgame
extends Node2D

signal finished(won: bool)

@export var prompt := "Get ready!"
@export var duration := 5
@export var win_on_timeout := false

var speed := 1.0

var _done := false
var _ti
