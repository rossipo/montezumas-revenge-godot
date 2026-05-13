extends Node

@warning_ignore("unused_signal")
#signal is fired whenever the player leaves a room
signal LEAVE_ROOM(side: Types.Side)

@warning_ignore("unused_signal")
#signal is fired by the game whenever the current room changed
signal ROOM_CHANGED()

@warning_ignore("unused_signal")
# signal is emitted whenever a body picks up a club
signal PICKUP_AMULET(emitter:Amulet, pickup_body:Node)

@warning_ignore("unused_signal")
# signal is emitted whenever a node hits an emerald
signal PICKUP_EMERALD(emitter:Emerald, pickup_node:Node)

@warning_ignore("unused_signal")
# signal is emitted whenever something hits a key
signal PICKUP_KEY(emitter:Key, pickup_node:Node)

@warning_ignore("unused_signal")
# signal is emitted whenever a node hits a sword
signal PICKUP_SWORD(emitter:Sword, pickup_node:Node)

@warning_ignore("unused_signal")
# signal is emitted whenever the player hits a torch
signal PICKUP_TORCH(emitter:Torch)

@warning_ignore("unused_signal")
#signal is fired whenever a body entered a door
signal ENTER_DOOR(emitter:Door, entree: Node, entered_at_left: bool)

@warning_ignore("unused_signal")
#signal is fired whenever the player hit a mob
signal PLAYER_HIT_MOB(mob: Mob)

@warning_ignore("unused_signal")
#signal is fired whenever the player died
signal PLAYER_DIED()

@warning_ignore("unused_signal")
# is sent by intro player controller wen it waits for level selection
signal WAITING_FOR_LEVEL_SELECTION()

@warning_ignore("unused_signal")
# is sent by intro player controller wen it waits for level selection
signal LEVEL_SELECTED(lvl: int)
