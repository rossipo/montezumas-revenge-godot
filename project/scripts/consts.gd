@tool
extends Node

const DIR_LEFT:float = -1.0
const DIR_RIGHT:float = 1.0

const PLAYER_WALK_SPEED:float = 100.0 # in px/s
const PLAYER_FALL_SPEED:float = 3.0*50.0 # in px/s
# max falling height is a little more than 3 blocks
const PLAYER_MAX_FALL_HEIGHT:float = 3.0 * 8.0 + 4.0 # in pixel

# upward/downward speed on rope in px/s
const PLAYER_ROPE_UP_SPEED = 25.0
const PLAYER_ROPE_DOWN_SPEED = 50.0

const PLAYER_LADDER_SPEED = 50.0

# in px/s
const CONVEYOR_BELT_SPEED = 50.0

const POINTS_FOR_KEY: int       = 50
const POINTS_FOR_SWORD: int     = 50
const POINTS_FOR_AMULET: int    = 100
const POINTS_FOR_DOOR: int      = 300
const POINTS_FOR_EMERALD: int   = 1000
const POINTS_FOR_SKULL: int     = 2000
const POINTS_FOR_SPIDER: int    = 2000
const POINTS_FOR_TORCH: int     = 3000

const COLOR_TRANSPARENT_MOB: Color = Color("#818181")

# duration of amulet timer (in sec)
const AMULET_DURATION:float = 5.0

# duration of visibility phases (in sec) of moving floors
const MOVING_FLOOR_VIS_DUR:float = 1.86
const MOVING_FLOOR_INVIS_DUR:float = 0.26

# duration of visibility/invisibility phases (in sec) of magic chains
const MAGIC_CHAIN_PHASE_DUR:float = 1.06

const SPIDER_CLIMB_PROB:float = 0.5
