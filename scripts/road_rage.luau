-- Road Rage 1.2: a race where you take the others out. Offline single player, game build 1.0.2.1, VISE 1.2.6.
-- Races: drive to a race icon on your map, stop there and hold gas and brake for two seconds.
-- Or set a marker on your map, open Road Rage on your phone and press Begin: the race follows the GPS route to it.
-- Cancel event in the app, or getting out, ends it. The app also has the drift handling: in races, always or off.
-- Your numbers are kept in .data/road_rage.json next to this script.

local TUNE = {
    pack = 5, racers = 3, -- rivals in all, and how many of them race ahead of you; the rest chase
    crew = 9, -- cars with drivers made ready at the start; wrecks go back into this group
    top_v = 95.0, min_v = 16.0, -- m/s, rivals stay between these
    push = 22.0, brake = 16.0, -- how hard rivals change speed, m/s each second
    -- racers ahead
    catch_v = 5.0, -- they let you come this much closer each second
    slower = 0.1, -- on fast roads racers ahead are at least this much slower than you until you are near them
    ease_v = 17.0, -- and never drive more than this much slower than you
    ahead_1 = 0.0, ahead_2 = 7.0, ahead_3 = 38.0, ahead_fast = 15.0, -- how close the racers ahead come down to you, nearest first: two of them beside you; the third comes down to ahead_fast on fast roads
    behind_1 = 13.0, behind_2 = 30.0, -- the same for the chasers
    beside = 3.5, -- metres to your side for those two
    tough = 1.12, -- rivals' health, 1 = 100
    steady = 1.0, -- keeps cars upright and on the road after bumping a railing (0 = the game's)
    slide = 0.94, -- a shallow bump against a railing keeps this much of the speed along the road (0 = the game's: cars snag and stop)
    sparks = 1.0, -- how many sparks fly when cars or railings touch, on top of the game's own (0 = none)
    arrow_size = 2.6, arrow_up = 1.4, arrow_gap = 5.0, arrow_turn = 30.0, arrow_far = 220.0, -- arrows at the bends (0 = none): size, height of the middle, metres apart, from which turn in degrees, from how far ahead
    banners = 1, -- our moving banners for takedowns, slams, air ...; 0 = the game's notices
    banner_size = 1.0, -- their size
    callouts = 0, -- 1 = a notice for every Shunt, Slam, Grind ...; 0 = only named in the takedown title
    outro = 6.0, -- seconds of camera shots with the result at the end (0 = none)
    vary = 1.0, -- how much each rival's pace changes by itself, like in the game's own races (0 = steady)
    block_v = 4.5, -- how fast they move over to block you, m/s sideways
    -- chasers behind
    attackers = 1, -- how many go for you at the same time
    ram_v = 9.0, -- how much faster than you a ram comes in
    slam_v = 6.0, -- sideways slam, m/s
    attack_s = 6.0, rest_s = 2.5,
    slow_v = 18.0, slow_s = 2.5, slow_full = 4.0, -- slower than this (m/s, less in tight bends) for slow_s seconds: chasers attack more and harder, at the most slow_full seconds later (slow_v 0 = off)
    traffic = 0.1, -- how much traffic there is in a race (1 = as usual, 0 = none)
    -- damage
    hp = 100.0, dmg_min = 8.0, dmg_from_v = 1.5, dmg_per_v = 4.0,
    dmg_yours = 1.0, dmg_its = 0.35, -- your hits count more than theirs
    shove_v = 5.0, -- your hit pushes a rival this hard to the side
    flee = 8.0, -- after your hit a racer pulls this many metres away, so hits can't be chained
    credit_s = 2.5, -- crashes this long after a hit are your takedown
    send_s = 4.0, -- a rival whose front is stopped by something this long after you touched it is your takedown too
    wreck_cam = 1, -- your own wreck: 1 = seen from the front, 0 = the game's camera
    cam = 1, -- takedown camera: 1 = cut to the wreck, 0 = stay with your car
    slow = 0.3, slow_s = 1.8, -- slow motion when the camera stays with you; the rest is in View
    cam_gap_s = 5.0, -- no second cut within this time
    grip = 3.2, -- how fast your car's direction of travel follows its nose (0 = the game's handling)
    grip_handbrake = 0.8,
    down = 0.55, -- extra weight on the wheels at speed, in g at 50 m/s
    friction = 1.35, -- tyre friction (1 = normal)
    power = 1.6, -- your engine: this much on top (1 = double)
    turn = 0.38, -- lighter steering: full lock turns the car at least this fast at speed, rad/s (0 = the game's)
    -- drift: brakes and steering together at speed bring the tail round; switched on the phone
    drift_brake = 0.42, drift_steer = 0.36, drift_v = 19.0, -- from this much brake, stick and speed (m/s) on
    drift_torque = 10.3, drift_gas = 0.25, -- how hard a drift swings the tail out, rad/s2, and the part of it that comes from the gas
    drift_back = 9.2, drift_damp = 4.8, drift_max = 42.0, -- what pulls it back; near this angle (degrees) it stops growing by itself
    drift_side = 39.0, drift_nose = 16.5, -- how much your way bends to where the nose points, m/s2: from the slide, and at once from the stick
    drift_soft = 8.5, -- the tail never speeds up or slows down harder than this, rad/s2
    drift_ease = 1.8, -- coming back to straight: turning speed allowed per radian still to go (higher = snappier)
    turn_soft = 6.0, -- without a drift: how fast the turning can change, rad/s2
    wheel_s = 0.08, -- without a drift: the wheel takes this long to follow the key or stick
    drift_first = 0.75, drift_rate = 0.6, drift_rise = 0.75, drift_resist = 1.8, -- the start: first push and the fastest the tail goes out, rad/s, seconds until it has its full force, and how much the tail resists until then
    drift_link = 0.7, drift_over = 1.1, -- seconds after a slide in which the stick alone starts one to the other side; how fast the tail may swing across, rad/s
    drift_counter = 1.05, -- how hard steering against it brings the tail back
    drift_bend = 1.5, -- never faster than this, rad/s
    hand_bend = 0.45, hand_tail = 0.3, hand_slow = 5.0, hand_v = 14.0, -- the handbrake in a drift: this much tighter, the tail further out, speed lost (m/s2); with the stick it starts a drift from this speed on (m/s)
    drift_low = 22.0, drift_pull = 7.0, -- below this speed (m/s) the tail gets calmer, a small slide ends by itself and the gas pulls (m/s2)
    drift_wild = 0.8, -- unrest from the road
    drift_regain = 0.8, drift_cost = 8.0, drift_kick = 0.22, drift_vary = 0.25, -- this part of the speed lost to the angle comes back as the car straightens on the gas
    corner = 18.0, -- how hard rivals take bends, m/s2 sideways
    rival_drive = 1, -- 1 = rivals turn in gradually, carry weight and let the tail out; 0 = as if on rails
    rival_grip = 32.0, rival_soft = 7.0, -- the most they can bend their way, m/s2, and how fast their turning can change, rad/s2
    rival_slide = 20.0, rival_jolt = 60.0, -- how far the tail comes out in a hard bend, degrees; how fast they get on the gas or brakes, m/s3
    horn = 0, -- 1 = scared rival drivers may honk
    forward = 0.6, -- the camera is put behind your car this long after the start, a takedown shot or your own wreck, seconds (0 = off)
    weapons = 0, -- 1 = weapons allowed
    god = 1,
    out = 15.0, -- a car with less than this % of health left is taken down, yours too
    real = 1.0, -- how much of the damage the game itself does to a car counts (0 = only the hits below)
    grind = 14.0, -- damage per second while you press a rival against a wall
    markers = 1, -- the game's own mission marker on each rival, in the world (not when it is close) and on the map
    checkpoints = 500.0, -- metres between the checkpoints on the route (0 = none, the pin stays)
    route_line = 1, -- the pink line along the race (0 = off)
    dot = 450.0, -- the pink dot at the start of a race shows from this many metres (0 = none)
    lives_km = 0.65, lives_min = 4, lives_max = 11, -- your lives: this many per km, within these limits
    broken = 1, -- cars lose windows, doors, bonnet and boot as they are hit; engine and wheels stay whole (0 = off)
    dents = 10.0, -- how deep real dents look (1 = the game's; its own races use 5 to 10)
    strong = 1, -- the game's "strong" setting for your car and the rivals
    progress = 1, -- how much of the way is behind you, in percent, in the game's box at the top
    wasted = 1, -- out of lives: 1 = your car blows up with you in it, 0 = only the end screen
    effects = 1.0, -- how strong the picture changes on takedowns and wrecks (0 = not at all)
    sound = 1, sound_v = 0.8, -- your own sounds in road_rage/sounds (0 = off) and how loud, up to 4
    rumble = 1.0, -- how strong the controller shakes when cars hit (0 = off)
    explode = 0.4, burn = 0.3, -- this part of the wrecked rivals blows up, this part catches fire, the rest just lies there; a Hot streak always blows up
    combo_s = 8.0, -- a takedown this soon after the last one makes a combo: 2x, 3x, then Hot streak (0 = off)
    bars = 0.16, -- height of the black bar at the top on takedowns and wrecks, in screen heights (0 = none); the progress box under it ends at 0.155
    bronze = 0.64, silver = 1.28, gold = 1.92, -- takedowns per km for each medal
    race_hold = 2.0, race_near = 25.0, -- at a race start: gas and brake held for this many seconds, this close to it (m)
    intro = 4.4, -- seconds of camera shots at the start (0 = none)
    your_hp = 91.5, dmg_you = 4.0, dmg_wall = 2.0, heal = 4.0, -- what rivals and walls do to you per m/s; healing per second
    crash_v = 18.0, crash_part = 0.32, reset_s = 1.2, -- losing more than crash_v at once wrecks you at once
    down_slow = 0.3, down_s = 2.9, after = 7.0, after_s = 0.8, after_most = 1, -- Wrecking Ball: how fast the stick pushes your wreck sideways (m/s), extra seconds to watch, takedowns that count per wreck
    -- how long you watch your own wreck (real seconds)
    leash = 50.0, -- this far from the route: back on it
    look_s = 2.6, look_min = 60.0, -- the point on the road a rival's driver looks at: this many seconds ahead
}

local MODELS = {
    "0x1E4C5B339626C217", -- Bravado Gauntlet Hellfire
    "0xC9B18CF6B7CCF553", -- Vapid Dominator ASP
    "0x006FB8715D528CAE", -- '19 Bravado Buffalo
}
local DRIVER = "0x203B84A16BA6BC77" -- mechanic
local GameUI = require("game_ui")
local Shapes = require("road_rage_shapes")
local N = vise.native.call
local function try(name: string, sig: string, ...: any): (boolean, any, any, any)
    return pcall(N, name, sig, ...)
end
local function log(text: string)
    vise.log("road rage: " .. text)
end


type Rival = {
    id: number, model: string, car: string, ped: string, role: string, mode: string, t: number, task_t: number,
    s: number, lat: number, want_lat: number, gap: number, v: number, v_slow: number, hp: number, touching: boolean, rel: number,
    your_part: number, its_part: number, hit_at: number, side: number, loose_until: number, dead_at: number, credit: boolean,
    blown: boolean, fate: string?, boom_at: number?, stuck: number, off: number, placed_at: number, behind: number, hurt_at: number, flee_until: number,
    touch_for: number, said: boolean, dropped: number, dropped_at: number,
    wander: number, wander_to: number, pace: number, mood: string, mood_until: number, pick_at: number, slot: number, beside: number, how: string,
    peak: number, nose: boolean, met_at: number, lost: number?,
}

local on, busy = false, false
local run = 0
local clock = 0.0
local pending: { any } = {}
local you: string? = nil
local rivals: { Rival } = {}
local wrecks: { Rival } = {}
local next_id = 0
local here: any = { s = 0, lat = 0, dx = 0, dy = 1, half = 8, z = 0 } -- where you are on the track
local your_v = 0.0
local good_s = 0.0 -- the last place you were driving properly
local back, slams, cleared = 0, 0, 0
local tell_t = 0.0
local takedowns, taken_hits, crashes = 0, 0, 0
local slow_until: number? = nil
local cam: number? = nil
local cam_on: Rival? = nil
local Look = { till = 0.0 } -- until then your camera is held straight behind the car
local cam_side = 1
-- Moves the mod's camera. fresh: a real cut. Said on every frame, the game keeps throwing away the last picture, and antialiasing, blur and focus go bad.
local function move_cam(x: number, y: number, z: number, tx: number, ty: number, tz: number, fresh: boolean)
    if fresh then
        pcall(vise.native.call, "CAMERA::SET_CAM_NEAR_CLIP", "i32,f32->", cam, 0.05) -- like the game's own camera; else 0.15
    end
    pcall(vise.native.call, "CAMERA::SET_CAM_COORD", "i32,v3,b->", cam, x, y, z, fresh)
    pcall(vise.native.call, "CAMERA::POINT_CAM_AT_COORD", "i32,v3->", cam, tx, ty, tz)
end
local last_cut = -100.0
local safe_until = 0.0 -- until then nothing hurts you
local spawn_after = 0.0
local env_on = false
local your_wrecks = 0
local tasks_failed: { [string]: boolean } = {}

local function alive(e: string?): boolean
    if e == nil or not vise.native.handle_valid(e) then
        return false
    end
    local ok, there = try("ENTITY::DOES_ENTITY_EXIST", "h->b", e)
    return ok and there == true
end
local function me(): string
    return N("PLAYER::PLAYER_PED_ID", "->h")
end
local function pos(e: string): (number, number, number)
    return N("ENTITY::GET_ENTITY_COORDS", "h,b->v3", e, true)
end
local function vel(e: string): (number, number, number)
    return N("ENTITY::GET_ENTITY_VELOCITY", "h,i32->v3", e, 0)
end
local function heading(e: string): number
    return N("ENTITY::GET_ENTITY_HEADING", "h->f32", e)
end
local function turn_between(a: number, b: number): number
    local d = (a - b) % (2 * math.pi)
    return if d > math.pi then d - 2 * math.pi else d
end
-- A call that may not work: says so once instead of every frame.
local function soft(name: string, sig: string, ...: any): (boolean, any, any, any)
    local ok, a, b, c = pcall(N, name, sig, ...)
    if not ok and not tasks_failed[name] then
        tasks_failed[name] = true
        log("FAILED " .. name .. ": " .. tostring(a))
    end
    return ok, a, b, c
end

local function near(kind: number, x: number, y: number, z: number, r: number, model: string, most: number?): { [string]: boolean }
    local found = {}
    local set = N("ITEMSETS::CREATE_ITEMSET", "b->i32", true)
    N("ENTITY::_GET_ENTITIES_NEAR_POINT", "v3,f32,i32,i32->i32", x, y, z, r, set, kind)
    for i = 0, math.min(N("ITEMSETS::GET_ITEMSET_SIZE", "i32->i32", set), most or 60) - 1 do
        local e = N("MISC::_GET_ENTITY_FROM_ITEM", "i32->h", N("ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET", "i32,i32->i32", i, set))
        if vise.native.handle_valid(e) and string.upper(tostring(N("ENTITY::GET_ENTITY_MODEL", "h->u64", e))) == string.upper(model) then
            found[e] = true
        end
    end
    N("ITEMSETS::DESTROY_ITEMSET", "i32->", set)
    return found
end

----------------------------------------------------------------------------
-- The track: the route of the race as a middle line, a point every 10 m, with the free width to each side.
-- s = metres along it, lat = metres to the right of the middle.
----------------------------------------------------------------------------

type Point = { x: number, y: number, z: number, half: number, fast: number, shift: number? }
local TRACK: { Point } = {} -- made at the start of each race
local TRACK_M = 0

type At = { s: number, lat: number, dx: number, dy: number, half: number, z: number }

-- Where on the track a point is. With a hint (metres) only that part is searched.
local function locate(x: number, y: number, hint: number?): At
    local from, to = 1, #TRACK - 1
    if hint ~= nil then
        from = math.clamp(hint // 10 - 14, 1, #TRACK - 1)
        to = math.clamp(hint // 10 + 16, 1, #TRACK - 1)
    end
    local best, at = math.huge, nil
    for i = from, to do
        local a, b = TRACK[i], TRACK[i + 1]
        local ex, ey = b.x - a.x, b.y - a.y
        local l2 = ex * ex + ey * ey
        local t = ((x - a.x) * ex + (y - a.y) * ey) / l2
        local c = math.clamp(t, 0, 1)
        local d = (x - a.x - ex * c) ^ 2 + (y - a.y - ey * c) ^ 2
        if d < best then
            local l = math.sqrt(l2)
            best = d
            at = { s = (i - 1 + c) * 10, lat = ((x - a.x) * ey - (y - a.y) * ex) / l, dx = ex / l, dy = ey / l,
                half = a.half + (b.half - a.half) * c, z = a.z + (b.z - a.z) * c }
        end
    end
    return at :: At
end

-- The point s metres along, lat to the right: x, y, z, heading, half width.
local function track_at(s: number, lat: number): (number, number, number, number, number)
    local f = math.clamp(s / 10, 0, #TRACK - 1.001)
    local i = math.floor(f)
    local a, b = TRACK[i + 1], TRACK[i + 2]
    local t = f - i
    local ex, ey = b.x - a.x, b.y - a.y
    local l = math.sqrt(ex * ex + ey * ey)
    return a.x + ex * t + ey / l * lat, a.y + ey * t - ex / l * lat, a.z + (b.z - a.z) * t, math.atan2(-ex, ey), a.half + (b.half - a.half) * t
end

-- The fastest a rival may go here.
local function corner_v(s: number): number
    return TRACK[math.clamp(math.floor(s / 10) + 2, 1, #TRACK)].fast
end

local function place(e: string, x: number, y: number, z: number, h: number, v: number)
    try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", e, x, y, z + 0.7, false, false, false, 0.0)
    try("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", e, 0.0, 0.0, h, 2, true)
    try("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,f32->b", e, 5.0)
    try("VEHICLE::SET_VEHICLE_FORWARD_SPEED", "h,f32,b->", e, v, false)
end

----------------------------------------------------------------------------
-- A route through the city: the game's own GPS line to the marker on your map, taken once at the start.
----------------------------------------------------------------------------

local goal = { x = 0.0, y = 0.0, z = 0.0 }
local measured = 0 -- track points up to here have their real width

local function marker(): boolean
    local ok, there = try("MAP::IS_WAYPOINT_ACTIVE", "->b")
    return ok and there == true
end

-- How fast each piece of the track can be driven: slow in tight bends, braking in time before them.
local function corner_speeds()
    local n = #TRACK
    for i = 1, n do
        local a, b, c = TRACK[math.max(i - 1, 1)], TRACK[i], TRACK[math.min(i + 1, n)]
        local bend = 0.0
        if i > 1 and i < n then
            bend = math.abs(turn_between(math.atan2(-(c.x - b.x), c.y - b.y), math.atan2(-(b.x - a.x), b.y - a.y)))
        end
        b.fast = if bend < 0.03 then 200 else math.max(math.sqrt(TUNE.corner * 10 / bend), 10)
    end
    for i = n - 1, 1, -1 do
        TRACK[i].fast = math.min(TRACK[i].fast, math.sqrt(TRACK[i + 1].fast ^ 2 + 2 * 12 * 10))
    end
end

local function use_track(points: { Point })
    TRACK = points
    TRACK_M = (#TRACK - 1) * 10
    corner_speeds()
end

-- The GPS line to the marker. It starts wherever you stand, at a petrol station with a loop around the pumps: that part, up to the first
-- real road, is left out. Second: how far you are from where the whole line starts.
local function gps_line(): ({ { x: number, y: number, z: number } }?, number)
    local ok, has = try("PATH::_HAS_ROUTE_IN_GPS_SLOT", "i32->b", 0)
    if not ok or has ~= true then
        return nil, 0
    end
    local _, count = try("PATH::_GET_POINTS_COUNT_OF_ROUTE_IN_GPS_SLOT", "i32->i32", 0)
    if type(count) ~= "number" or count < 3 or count > 4096 then
        return nil, 0
    end
    local list = {}
    local out, index = buffer.create(64), buffer.create(16)
    for k = 0, count - 1 do
        buffer.fill(out, 0, 0)
        buffer.fill(index, 0, 0)
        buffer.writei32(index, 0, k)
        if not try("PATH::_GET_POINT_OF_ROUTE_IN_GPS_SLOT", "i32,buf,buf->b", 0, index, out) then
            return nil, 0
        end
        local x, y, z = buffer.readf32(out, 0), buffer.readf32(out, 4), buffer.readf32(out, 8)
        if x ~= x or math.abs(x) > 20000 or math.abs(y) > 20000 or (x == 0 and y == 0) then
            return nil, 0
        end
        table.insert(list, { x = x, y = y, z = z })
    end
    local px, py = pos(me())
    local away = math.sqrt((list[1].x - px) ^ 2 + (list[1].y - py) ^ 2)
    local run = 0.0
    for i = 1, #list - 2 do
        if i > 1 then
            run += math.sqrt((list[i].x - list[i - 1].x) ^ 2 + (list[i].y - list[i - 1].y) ^ 2)
        end
        if run > 400 then
            break -- no road near: the line stays as it is
        end
        local ok, road = try("PATH::IS_POINT_ON_ROAD", "v3->b", list[i].x, list[i].y, list[i].z)
        if ok and road == true then
            if i > 1 then
                list = table.move(list, i, #list, 1, {})
            end
            break
        end
    end
    return list, away
end

-- Any line of points as a track: one every 10 m, corners a little rounded.
local function as_track(list: { { x: number, y: number, z: number } }): { Point }
    local out: { Point } = {}
    local last = list[1]
    table.insert(out, { x = last.x, y = last.y, z = last.z, half = 3.5, fast = 200 })
    local left = 10.0
    for i = 2, #list do
        local b = list[i]
        local d = math.sqrt((b.x - last.x) ^ 2 + (b.y - last.y) ^ 2)
        local at = 0.0
        while d > 0 and at + left <= d do
            at += left
            left = 10
            local t = at / d
            table.insert(out, { x = last.x + (b.x - last.x) * t, y = last.y + (b.y - last.y) * t, z = last.z + (b.z - last.z) * t, half = 3.5, fast = 200 })
        end
        left -= d - at
        last = b
    end
    for _ = 1, 2 do
        local was = table.clone(out)
        for i = 2, #out - 1 do
            local a, b, c = was[i - 1], was[i], was[i + 1]
            out[i] = { x = (a.x + 2 * b.x + c.x) / 4, y = (a.y + 2 * b.y + c.y) / 4, z = b.z, half = 3.5, fast = 200 }
        end
    end
    return out
end

-- The track from the GPS line, once, at the start. Says why when it can't.
local function route_track(): string?
    local line, away = gps_line()
    if line == nil then
        return "no route"
    end
    if away > 80 then
        return "route not ready"
    end
    local points = as_track(line)
    if #points < 6 then
        return "too short"
    end
    use_track(points)
    measured = 0
    return nil
end

-- what: 1 = the fixed world, 17 = loose objects too, such as plastic barriers and signs
local function probe(x1: number, y1: number, z1: number, x2: number, y2: number, z2: number, what: number?): (number?, number, number)
    local ok, id = try("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", x1, y1, z1, x2, y2, z2, what or 1, you, 4)
    if not ok then
        return nil, 0, 0
    end
    local hit, at = buffer.create(16), buffer.create(16)
    try("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->i32", id, hit, at, buffer.create(16), buffer.create(16), false)
    if buffer.readu8(hit, 0) == 0 then
        return nil, 0, 0
    end
    return buffer.readf32(at, 0), buffer.readf32(at, 4), buffer.readf32(at, 8)
end

-- How wide the street is, a bit ahead of the cars: out from the middle until a kerb, a wall or a drop.
local function measure()
    for _ = 1, 2 do
        local i = measured + 1
        if i >= #TRACK or i * 10 > here.s + 190 then
            return
        end
        local p, q, o = TRACK[i], TRACK[i + 1], TRACK[math.max(i - 1, 1)]
        local ex, ey = q.x - o.x, q.y - o.y
        local l = math.max(math.sqrt(ex * ex + ey * ey), 0.1)
        local rx, ry = ey / l, -ex / l
        local gx, _, gz = probe(p.x, p.y, p.z + 3, p.x, p.y, p.z - 5)
        if gx == nil then
            if i * 10 > here.s + 40 then
                return -- the ground isn't there yet
            end
            measured = i
            continue
        end
        local free = { 0.0, 0.0 }
        for k, side in { -1, 1 } do
            local was = gz
            local d = 0.8
            while d < 11 do
                local cx, _, cz = probe(p.x + rx * side * d, p.y + ry * side * d, was + 1.2, p.x + rx * side * d, p.y + ry * side * d, was - 1.2)
                if cx == nil or math.abs(cz - was) > 0.1 then
                    break
                end
                was = cz
                d += 0.8
            end
            d -= 0.8
            local wx, wy = probe(p.x, p.y, gz + 0.5, p.x + rx * side * (d + 0.8), p.y + ry * side * (d + 0.8), was + 0.5)
            free[k] = if wx ~= nil then math.min(d, math.sqrt((wx - p.x) ^ 2 + (wy - p.y) ^ 2)) else d
        end
        -- To the middle of the street, but without kinks in the line.
        local before = if i > 1 then TRACK[i - 1].shift or 0 else 0
        local shift = math.clamp(math.clamp((free[2] - free[1]) / 2, -4, 4), before - 1.2, before + 1.2)
        TRACK[i] = { x = p.x + rx * shift, y = p.y + ry * shift, z = gz, half = math.clamp(math.min(free[1] + shift, free[2] - shift), 2.2, 9), fast = p.fast, shift = shift }
        measured = i
    end
end

----------------------------------------------------------------------------
-- World: no traffic, no police, no weapons
----------------------------------------------------------------------------

local NO_WEAPONS = {}
for _, n in {
    "INPUT_ATTACK", "INPUT_ATTACK2", "INPUT_AIM", "INPUT_VEH_ATTACK", "INPUT_VEH_ATTACK2", "INPUT_VEH_AIM",
    "INPUT_VEH_PASSENGER_ATTACK", "INPUT_VEH_PASSENGER_AIM", "INPUT_VEH_SELECT_NEXT_WEAPON", "INPUT_VEH_SELECT_PREV_WEAPON",
    "INPUT_SELECT_WEAPON", "INPUT_VEH_DRIVEBY", "INPUT_OPEN_WHEEL_MENU", "INPUT_VEH_TOGGLE_HOLSTER", "INPUT_TOGGLE_HOLSTER",
} do
    table.insert(NO_WEAPONS, vise.joaat(n))
end

-- Keeps fire engines, ambulances and police from being sent out around here.
local no_help: number? = nil
local no_help_at = { x = 0.0, y = 0.0 }
local function no_emergency(on_now: boolean)
    if no_help ~= nil then
        try("MISC::REMOVE_DISPATCH_SPAWN_BLOCKING_AREA", "i32->", no_help)
        no_help = nil
    end
    if on_now and alive(you) then
        local x, y, z = pos(you :: string)
        no_help_at = { x = x, y = y }
        local ok, id = soft("MISC::_INSERT_DISPATCH_BLOCKING_SPHERE", "v3,f32->i32", x, y, z, 1500.0)
        no_help = if ok and type(id) == "number" then id else nil
    end
end

-- The gun stays put away: switching the buttons off alone still let you aim.
local UNARMED = vise.joaat("WEAPON_UNARMED")
local HELD = buffer.create(16)
-- ped: who began the race. Everything the race does to a character goes to this one, also when you switch to the other.
-- cut: ends the race when the game has other plans; true when it did.
-- god, car_god, engine, body, fuel: how it was before the race. riders: who else sits in the car; safe_till: how long they are kept from harm after WASTED.
local Racer = { ped = nil :: string?, cut = nil :: any, god = false, car_god = false, engine = 1.0, body = 1.0, fuel = 1.0, riders = {} :: { { ped: string, god: boolean } }, safe_till = 0.0,
    owed = nil :: string?, owed_at = 0.0 } -- owed: the car that still gets its old wear back
local function hands_empty(ped: string)
    local ok = soft("WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", ped, HELD, 0, true)
    if ok and buffer.readu32(HELD, 0) ~= UNARMED then
        soft("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", ped, UNARMED, true, 0, false, false, 0)
    end
end

-- The game's own cars on the route, a few of them. Seen every 0.6 s; in between they are where their speed takes them.
type Other = { s: number, lat: number, v: number, t: number, still: number }
local Traffic = { open = false, list = {} :: { [string]: Other } }
-- Driving slowly to be safe: the risk grows from 0 to 1.
local Slow = { t = 0.0, risk = 0.0 }
local most_wanted: number? = nil -- the game's own limit, given back after the race
local function environment(first: boolean)
    if first then
        env_on = true
        Traffic.open, Traffic.list, Slow.t, Slow.risk = false, {}, 0, 0
        if most_wanted == nil then
            local ok, most = try("PLAYER::GET_MAX_WANTED_LEVEL", "->i32")
            most_wanted = if ok and type(most) == "number" then most else 5
        end
        try("PLAYER::SET_MAX_WANTED_LEVEL", "i32->", 0)
        try("VEHICLE::_SET_VEHICLE_DENSITY_MULTIPLIER_CAP", "f32->", TUNE.traffic)
        try("VEHICLE::_CLEAR_AMBIENT_VEHICLE_POPULATION", "->")
        try("VEHICLE::_CLEAR_AMBIENT_ROAD_POPULATION", "->")
    end
    for _, n in {
        "SET_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME", "_SET_VEHICLE_DENSITY_MULTIPLIER_ON_ROADS_THIS_FRAME",
        "SET_RANDOM_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME", "SET_PARKED_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME",
    } do
        try("VEHICLE::" .. n, "f32->", if Traffic.open and n ~= "SET_PARKED_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME" then TUNE.traffic else 0.0)
    end
    if TUNE.weapons == 0 and Racer.ped ~= nil and me() == Racer.ped then
        hands_empty(Racer.ped)
        local ok, off = soft("WEAPON::_IS_WEAPON_SELECTION_DISABLED_FOR_PED", "h->b", Racer.ped)
        if not ok or off ~= true then
            soft("WEAPON::_DISABLE_WEAPON_SELECTION_FOR_PED", "h,b,i32->", Racer.ped, true, 0) -- as the game does it at the bed
        end
        for _, c in NO_WEAPONS do
            soft("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, c, true)
        end
        soft("PLAYER::DISABLE_PLAYER_FIRING", "->") -- for this frame
    end
    try("PLAYER::CLEAR_PLAYER_WANTED_LEVEL", "h->", me())
end

local function environment_back()
    if not env_on then
        return
    end
    env_on = false
    if most_wanted ~= nil then
        try("PLAYER::SET_MAX_WANTED_LEVEL", "i32->", most_wanted)
        most_wanted = nil
    end
    no_emergency(false)
    soft("WEAPON::_ENABLE_WEAPON_SELECTION_FOR_PED", "h,b->", if alive(Racer.ped) then Racer.ped else me(), true)
    try("VEHICLE::_SET_VEHICLE_DENSITY_MULTIPLIER_CAP", "f32->", 1.0)
end

----------------------------------------------------------------------------
-- Your car: arcade handling
----------------------------------------------------------------------------

-- What you choose on the phone; kept in .data/road_rage.json.
local Settings = { drift = "race" }
local DRIFTS = { { "race", "Road Rage" }, { "always", "Always" }, { "off", "Off" } }
do
    local ok, was = pcall(vise.storage.get, "settings")
    for _, d in DRIFTS do
        if ok and type(was) == "table" and was.drift == d[1] then
            Settings.drift = d[1]
        end
    end
end
-- step: 1 = the next one, -1 = the one before
function Settings.turn_drift(step: number)
    for i, d in DRIFTS do
        if d[1] == Settings.drift then
            Settings.drift = DRIFTS[(i - 1 + step) % #DRIFTS + 1][1]
            break
        end
    end
    log("drift handling: " .. Settings.drift)
    local ok, done = pcall(vise.storage.set, "settings", { drift = Settings.drift })
    if not ok or done == false then
        log("settings not saved: " .. tostring(done))
    end
end
function Settings.drift_name(): string
    for _, d in DRIFTS do
        if d[1] == Settings.drift then
            return d[2]
        end
    end
    return "-"
end

local HANDBRAKE = vise.joaat("INPUT_VEH_HANDBRAKE")
local STEER = vise.joaat("INPUT_VEH_MOVE_LR")

-- Drift, arcade style: the brakes force it with a first push, then one amount of drift grows
-- with stick and gas and shrinks when you steer against it or do nothing. Its force fades towards a largest angle, so it swings and
-- wobbles but doesn't spin by itself; full lock with the brakes on still does.
local Drift = { on = false, side = 0.0, ended = -100.0, t = 0.0, v = 0.0, dir = 0.0, swing = 0.0, stick = 0.0, out = 0.0, most = 0.0, air = 0.0,
    amount = 0.0, idle = 0.0, pool = 0.0, kick = 0.0, luck = 0.0, exit = 0.0,
    calm = 0.0, wheel = 0.0, yaw = 0.0, hand = 0.0 }
local GAS_PEDAL, BRAKE_PEDAL = vise.joaat("INPUT_VEH_ACCELERATE"), vise.joaat("INPUT_VEH_BRAKE")
function Drift.stop(why: string)
    if Drift.on then
        Drift.on, Drift.out = false, 1.1
        Drift.exit = if why == "straight" or why == "let go, slow" then 0.7 else 0 -- some of the lost speed comes back on the way out
        Drift.pool = math.min(Drift.pool, 4)
        Drift.ended = if why == "straight" or why == "let go, slow" then clock else -100
    end
end
function Drift.step(dt: number, car: string, vx: number, vy: number, vz: number, v: number, h: number, steer: number, pulled: boolean): boolean
    local _, gas = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, GAS_PEDAL)
    local _, brake = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, BRAKE_PEDAL)
    gas, brake = if type(gas) == "number" then gas else 0, if type(brake) == "number" then brake else 0
    local real = math.atan2(-vx, vy)
    if not Drift.on then
        local flick = clock - Drift.ended < TUNE.drift_link and gas > 0.2 and -steer * Drift.side < -0.2 -- right after a slide: over to the other side
        local by_hand = pulled and math.abs(steer) >= TUNE.drift_steer
        if Settings.drift == "off" or v < (if flick then 13 elseif by_hand then TUNE.hand_v else TUNE.drift_v)
            or not flick and not by_hand and (brake < TUNE.drift_brake or math.abs(steer) < TUNE.drift_steer) then
            return false
        end
        Drift.on, Drift.t, Drift.v, Drift.dir, Drift.most, Drift.stick = true, if flick then TUNE.drift_rise else 0, v, real, 0, 0
        Drift.swing = (if steer > 0 then -1 else 1) * TUNE.drift_first * (if flick then 0.35 else 1)
        Drift.ended = -100
        Drift.amount, Drift.idle, Drift.pool, Drift.kick, Drift.exit = 0, 0, 0, 0, 0
        Drift.luck = math.random() * 100
        Drift.calm, Drift.hand = 0, 0
    end
    dt = math.min(dt, 0.05)
    Drift.hand += ((if pulled then 1 else 0) - Drift.hand) * math.min(dt / 0.12, 1)
    Drift.t += dt
    -- Left is positive: slip is how far the nose points left of the way it travels.
    local slip = turn_between(h, real)
    if slip > math.pi then
        slip -= 2 * math.pi
    end
    Drift.stick += (-steer - Drift.stick) * math.min(dt / 0.1, 1) -- a car answers a little late
    Drift.most = math.max(Drift.most, math.abs(slip))
    if math.abs(slip) > 0.1 then
        Drift.side = math.sign(slip)
    end
    if v < 11 or math.abs(v - Drift.v) > 5 or math.abs(turn_between(real, Drift.dir)) > 0.35 then
        Drift.stop(if v < 11 then "slow" else string.format("a bump (speed %+.1f m/s, line %+.0f degrees)", v - Drift.v, math.deg(turn_between(real, Drift.dir))))
        return false
    end
    local low = math.clamp((v - 12) / (TUNE.drift_low - 12), 0, 1) -- 1: fast enough for a full drift
    local held = math.abs(steer) > 0.12 -- also a careful stick counts
    if not held and Drift.most > 0.26 and low < 0.8 and math.abs(slip) < math.rad(7) then
        Drift.stop("let go, slow")
        return false
    end
    -- Nearly straight: the tail is caught softly and that's it, no wobbling. Only the stick keeps a drift alive here: held to the other side
    -- it carries over into the next one, back into the same bend it goes on.
    local calm = Drift.t > TUNE.drift_rise and math.abs(slip) < math.rad(9) and not held
    Drift.calm = if calm then Drift.calm + dt else 0
    if calm and ((math.abs(slip) < math.rad(2) and math.abs(Drift.swing) < 0.3) or Drift.calm > 0.8) then
        Drift.stop("straight")
        return false
    end
    local stick = Drift.stick
    Drift.idle = if math.abs(steer) < 0.15 then Drift.idle + dt else 0
    local against = stick * slip < 0
    local keep = math.clamp(1 - (Drift.idle - 0.15) / 0.45, 0, 1) -- hands off: the gas alone doesn't hold it for long
    local want = stick * (if against then TUNE.drift_counter else 1 - TUNE.drift_gas)
        + math.clamp(slip / 0.2, -1, 1) * gas * TUNE.drift_gas * keep * (if against then 0.4 else 1)
    if calm then
        want = 0
    end
    Drift.amount += (want - Drift.amount) * math.min(dt / (if calm then 0.08 else 0.17), 1)
    -- No two alike: the brakes throw the tail out further for a second, and it wanders a little.
    Drift.kick = math.max(Drift.kick - dt / 1.2, brake)
    local big = if against then 1 else 1 + TUNE.drift_kick * Drift.kick + TUNE.drift_vary * math.clamp(math.noise(clock * 0.9, Drift.luck, 0.37) * 2, -1, 1) + TUNE.hand_tail * Drift.hand
    local most = math.rad(TUNE.drift_max) * (0.5 + 0.5 * big)
    local fades = if Drift.amount * slip > 0 then math.max(1 - (slip / most) ^ 2, 0) else 1
    local rise = math.clamp(Drift.t / math.max(TUNE.drift_rise, 0.01), 0, 1) -- the tail comes out evenly instead of jumping
    local turn = TUNE.drift_torque * big * Drift.amount * fades * (0.35 + 0.65 * low) * (0.7 + 0.3 * rise) - (if calm then 6.5 else TUNE.drift_back * (2.2 - 1.2 * low)) * slip
        - ((if calm then 5 else TUNE.drift_damp * (1.8 - 0.8 * low)) + TUNE.drift_resist * (1 - rise)) * Drift.swing
        + TUNE.drift_wild * math.noise(clock * 1.9, 7.7)
    if math.abs(slip) > most then
        turn -= 8 * (math.abs(slip) - most) * math.sign(slip)
    end
    -- Coming back with nothing held: the closer to straight, the slower, so it doesn't stop dead there.
    if not held and Drift.swing * slip < 0 then
        local over = math.abs(Drift.swing) - (TUNE.drift_ease * math.abs(slip) + 0.3)
        if over > 0 then
            turn -= math.sign(Drift.swing) * over * 8
        end
    end
    local fast = math.abs(Drift.swing) - (if Drift.t > TUNE.drift_rise + 0.2 then TUNE.drift_over else TUNE.drift_rate * (1 + 0.6 * Drift.hand))
    if Drift.swing * slip >= 0 and fast > 0 then
        turn -= math.sign(Drift.swing) * fast * 14 -- outwards at an even speed
    end
    Drift.swing += math.clamp(turn, -TUNE.drift_soft, TUNE.drift_soft) * dt
    local side = math.sin(slip)
    local nose = 0.7 + 0.3 * math.clamp(stick * slip / 0.2, -1, 1) -- steering against the slide bends the line less, without a jump
    local tight = if stick * slip > 0 then 1 + TUNE.hand_bend * Drift.hand else 1 -- not while steering against the slide
    local most_bend = TUNE.drift_bend * (1 + 0.4 * Drift.hand)
    local bend = math.clamp((TUNE.drift_side * side + TUNE.drift_nose * stick * nose) * tight / v, -most_bend, most_bend)
    local lost = TUNE.drift_cost * side * side * dt
    Drift.v -= lost + ((if gas > 0.3 then 0.5 else 4) + 7 * brake + TUNE.hand_slow * Drift.hand) * dt
    Drift.pool += lost * TUNE.drift_regain
    if gas > 0.3 and math.abs(slip) < 0.44 then
        local more = math.min(Drift.pool, 9 * (1 - math.abs(slip) / 0.44) * dt)
        Drift.v += more
        Drift.pool -= more
    end
    if gas > 0.3 then
        Drift.v += TUNE.drift_pull * (1 - low) * math.max(math.cos(slip * 1.6), 0) * dt
    end
    Drift.dir += turn_between(real, Drift.dir) * 0.15 + bend * dt
    local nz = vz - TUNE.down * 9.8 * math.min((v / 50) ^ 2, 1.5) * dt
    try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, -math.sin(Drift.dir) * Drift.v, math.cos(Drift.dir) * Drift.v, nz)
    local seen, wx, wy, wz = try("ENTITY::GET_ENTITY_ROTATION_VELOCITY", "h->v3", car)
    if seen then
        Drift.yaw = wz + (bend + Drift.swing - wz) * math.min(20 * dt, 1)
        try("ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->", car, wx, wy, Drift.yaw)
    end
    return true
end

local function handling(dt: number, car: string)
    local vx, vy, vz = vel(car)
    local v = math.sqrt(vx * vx + vy * vy)
    local ok, wheels = try("VEHICLE::IS_VEHICLE_ON_ALL_WHEELS", "h->b", car)
    Drift.out = math.max(Drift.out - dt, 0)
    Drift.air = if ok and wheels == true then 0 else Drift.air + dt
    -- A drift goes on with a wheel in the air for a moment, and waits a little longer before it ends.
    if TUNE.grip <= 0 or v < 8 or (Drift.air > 0 and not (Drift.on and Drift.air < 0.3)) then
        if v < 8 or Drift.air > 0.8 then
            Drift.stop(if v < 8 then "slow" else "off the ground")
        end
        return
    end
    local h = heading(car)
    local fx, fy = -math.sin(h), math.cos(h)
    local along = vx * fx + vy * fy
    if along < (if Drift.on then 0.26 else 0.6) * v then
        Drift.stop("spun")
        return -- sliding sideways or going backwards: a real spin stays a spin
    end
    local _, brake = try("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, HANDBRAKE)
    local k = math.min((if brake == true then TUNE.grip_handbrake else TUNE.grip) * dt, 1)
    -- Steering: at speed the game turns the car in lazily; make sure the stick gives at least this much turn.
    local got, stick = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, STEER)
    local steer = if got and type(stick) == "number" then stick else 0
    Drift.wheel += (steer - Drift.wheel) * math.min(dt / math.max(TUNE.wheel_s, 0.01), 1)
    if Drift.step(dt, car, vx, vy, vz, v, h, steer, brake == true) then
        return
    end
    k *= 1 - 0.75 * Drift.out -- out of a drift the grip comes back gently
    steer = Drift.wheel
    local seen, wx, wy, wz = try("ENTITY::GET_ENTITY_ROTATION_VELOCITY", "h->v3", car)
    if seen and v > 15 then
        local yaw = wz
        if TUNE.turn > 0 and math.abs(steer) > 0.08 then
            local want = -steer * TUNE.turn * math.min(1, 45 / v)
            if want * wz < 0 or math.abs(want) > math.abs(wz) then
                yaw = wz + (want - wz) * math.min(14 * dt, 1)
            end
        end
        -- Never from one side to the other at once: no twitching. A hit changes far more in one frame and goes through.
        if TUNE.turn_soft > 0 and math.abs(wz - Drift.yaw) < 0.5 then
            yaw = math.clamp(yaw, Drift.yaw - TUNE.turn_soft * dt, Drift.yaw + TUNE.turn_soft * dt)
        end
        if yaw ~= wz then
            try("ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->", car, wx, wy, yaw)
        end
        Drift.yaw = yaw
    end
    if Drift.exit > 0 then
        Drift.exit -= dt
        local _, gas = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, GAS_PEDAL)
        if type(gas) == "number" and gas > 0.3 then
            local more = math.min(Drift.pool, 7 * dt)
            Drift.pool -= more
            v += more
        end
    end
    -- Turn the direction of travel towards the nose, keeping the speed.
    local nx, ny = vx + (fx * v - vx) * k, vy + (fy * v - vy) * k
    local l = math.max(math.sqrt(nx * nx + ny * ny), 0.1)
    -- Pushed onto the road: never upwards faster than the road itself climbs, plus some weight.
    local nz = vz - TUNE.down * 9.8 * math.min((v / 50) ^ 2, 1.5) * dt
    try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, nx / l * v, ny / l * v, nz)
end

-- The car's own health, the one the game lowers when it is damaged: 0 to 1 in this game, here in %.
local function health_of(car: string): number?
    local ok, h = try("VEHICLE::GET_VEHICLE_BODY_HEALTH", "h->f32", car)
    return if ok and type(h) == "number" then h * 100 else nil
end
-- How much the game took since the last look, in %. Only read: a value written to it comes back up to 9 % off, a frame later.
local seen_health: { [string]: { h: number, from: number } } = {}
local function look_again(car: string)
    seen_health[car] = { h = 100, from = clock + 0.4 }
end
local function game_took(car: string): number
    local h = health_of(car)
    local was = seen_health[car]
    if h == nil then
        return 0
    elseif was == nil or clock < was.from then
        seen_health[car] = { h = h, from = if was ~= nil then was.from else 0 }
        return 0
    end
    local drop = was.h - h
    was.h = h
    return if drop > 0.3 then drop * TUNE.real else 0
end
local function full_tank(car: string)
    soft("VEHICLE::_SET_PETROL_LEVEL_FRACTION", "h,f32->", car, 1.0)
    soft("VEHICLE::_SET_MIN_PETROL_LEVEL_FRACTION", "h,f32->", car, 1.0)
end

-- "Always" on the phone: the race's steering, grip and drift in any car you drive outside of races. The engine, damage and fuel stay the game's.
local Roam = { car = nil :: string?, look_in = 0.0, v = 0.0, rest = 0.0 }
function Roam.leave()
    local car = Roam.car
    Roam.car, Roam.look_in = nil, 0
    if car ~= nil then
        Drift.on = false
        if alive(car) then
            soft("VEHICLE::SET_VEHICLE_FRICTION_OVERRIDE", "h,f32->", car, 1.0)
        end
    end
end
-- The car you drive yourself; nil on foot, as a passenger, in cutscenes and in anything that isn't a car.
function Roam.yours(): string?
    local ped = me()
    if not alive(ped) or N("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false) ~= true then
        return nil
    end
    local car = N("PED::GET_VEHICLE_PED_IS_USING", "h->h", ped)
    if not alive(car) or N("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", car, -1) ~= ped then
        return nil
    end
    local _, is_car = soft("VEHICLE::IS_THIS_MODEL_A_CAR", "u64->b", N("ENTITY::GET_ENTITY_MODEL", "h->u64", car))
    local _, scene = soft("ANIMSCENE::_IS_CUTSCENE_PLAYING", "->b")
    return if is_car == true and scene ~= true then car else nil
end
-- The game's own sign for missions, its races and other events.
function Roam.mission(): boolean
    local ok, now = pcall(function()
        return vise.gameui.mission_flag()
    end)
    return ok and now == true
end
-- Races are for free roam. Roam.why: what is in the way, nil when nothing is.
function Roam.look()
    local _, stars = try("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", me())
    local _, scene = soft("ANIMSCENE::_IS_CUTSCENE_PLAYING", "->b")
    Roam.why = if Roam.mission() then "Not during a mission"
        elseif type(stars) == "number" and stars > 0 then "Lose the cops first"
        elseif scene == true or N("ENTITY::IS_ENTITY_DEAD", "h->b", me()) == true then "Not right now"
        else nil
end
-- Our handling writes the car's speed every frame and would undo what a collision did to it. So after any contact the game has the car to itself for a moment.
function Roam.hit(dt: number, car: string): boolean
    local vx, vy, vz = vel(car)
    local v = math.sqrt(vx * vx + vy * vy + vz * vz)
    local _, touch = soft("ENTITY::HAS_ENTITY_COLLIDED_WITH_ANYTHING", "h->b", car)
    local lost = Roam.v - v
    Roam.v = v
    if touch == true or lost > 0.8 + 30 * dt then -- harder than any brakes
        if Roam.rest <= 0 then
            Drift.stop("a hit")
            Drift.pool, Drift.exit, Drift.out = 0, 0, 0
            soft("VEHICLE::SET_VEHICLE_FRICTION_OVERRIDE", "h,f32->", car, 1.0)
        end
        Roam.rest = 0.6
    elseif Roam.rest > 0 then
        Roam.rest -= dt
        if Roam.rest <= 0 then
            local _, _, _, turning = try("ENTITY::GET_ENTITY_ROTATION_VELOCITY", "h->v3", car)
            Drift.yaw, Drift.out = if type(turning) == "number" then turning else 0, 1.1 -- the grip comes back gently
            soft("VEHICLE::SET_VEHICLE_FRICTION_OVERRIDE", "h,f32->", car, TUNE.friction)
        end
    end
    return Roam.rest > 0
end
function Roam.step(dt: number)
    if Settings.drift ~= "always" then
        if Roam.car ~= nil then
            Roam.leave()
        end
        return
    end
    Roam.look_in -= dt
    if Roam.look_in <= 0 or not alive(Roam.car) then
        Roam.look_in = 0.5
        local now = Roam.yours()
        if now ~= Roam.car then
            Roam.leave()
            Roam.look_in = 0.5
            if now ~= nil then
                Roam.car, Roam.v, Roam.rest = now, 0, 0
                soft("VEHICLE::SET_VEHICLE_FRICTION_OVERRIDE", "h,f32->", now, TUNE.friction)
            end
        end
    end
    if Roam.car ~= nil and dt > 0 and not Roam.hit(dt, Roam.car) then
        handling(dt, Roam.car)
    end
end

-- Everything the race changed on your car, back to the game's.
local function car_back(car: string)
    try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", car, false)
    try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", car, false)
    soft("VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE", "h,f32->", car, 0.0) -- 0 is normal: it comes on top of the engine
    soft("VEHICLE::SET_VEHICLE_FRICTION_OVERRIDE", "h,f32->", car, 1.0)
    soft("VEHICLE::SET_VEHICLE_TYRES_CAN_BURST", "h,b->", car, true)
    soft("VEHICLE::SET_VEHICLE_STRONG", "h,b->", car, false)
    soft("VEHICLE::SET_VEHICLE_HAS_STRONG_AXLES", "h,b->", car, false)
    soft("VEHICLE::_SET_MIN_PETROL_LEVEL_FRACTION", "h,f32->", car, 0.0)
    soft("VEHICLE::_SET_VEHICLE_DEFORMATION_SCALE", "h,f32->", car, 1.0)
end

local function is_god(e: string): boolean
    local ok, soft_one = try("ENTITY::GET_ENTITY_CAN_BE_DAMAGED", "h->b", e)
    return ok and soft_one == false
end
-- What the race changes and gives back: not a free repair and a full tank, and a trainer's god mode stays on.
function Racer.note(car: string)
    local same = Racer.owed == car -- the same race again: what it was before the first one still counts
    local e0, b0, f0, g0 = Racer.engine, Racer.body, Racer.fuel, Racer.car_god
    Racer.owed = nil
    local _, engine = try("VEHICLE::GET_VEHICLE_ENGINE_HEALTH", "h->f32", car)
    local _, body = try("VEHICLE::GET_VEHICLE_BODY_HEALTH", "h->f32", car)
    local holds, has = buffer.create(16), buffer.create(16)
    local ok = try("VEHICLE::_GET_VEHICLE_PETROL_CAPACITY_AND_LEVEL", "h,buf,buf->", car, holds, has)
    local most = buffer.readf32(holds, 0)
    Racer.car_god = is_god(car)
    Racer.engine = if type(engine) == "number" then math.clamp(engine, 0, 1) else 1
    Racer.body = if type(body) == "number" then math.clamp(body, 0, 1) else 1
    Racer.fuel = if ok and most > 0 then math.clamp(buffer.readf32(has, 0) / most, 0, 1) else 1
    if same then
        Racer.engine, Racer.body, Racer.fuel, Racer.car_god = e0, b0, f0, g0
    end
    Racer.free_riders()
    local _, seats = try("VEHICLE::GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS", "h->i32", car)
    for seat = 0, (if type(seats) == "number" then seats else 0) - 1 do
        local there, ped = try("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", car, seat)
        if there and alive(ped) and ped ~= Racer.ped then
            table.insert(Racer.riders, { ped = ped, god = is_god(ped) })
            try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", ped, true)
        end
    end
end
function Racer.give_back(car: string)
    Racer.owed = nil
    if Racer.engine < 0.99 then -- damage given this way counts five times: 0.98 reads 0.90, 0.80 is a dead engine
        try("VEHICLE::SET_VEHICLE_ENGINE_HEALTH", "h,f32->", car, 1 - (1 - Racer.engine) / 5)
        local ok, now = try("VEHICLE::GET_VEHICLE_ENGINE_HEALTH", "h->f32", car)
        if not ok or math.abs(now - Racer.engine) > 0.1 then
            try("VEHICLE::SET_VEHICLE_ENGINE_HEALTH", "h,f32->", car, 1.0) -- another kind of car: rather a good engine than a broken one
        end
    end
    soft("VEHICLE::SET_VEHICLE_BODY_HEALTH", "h,f32->", car, Racer.body)
    soft("VEHICLE::_SET_PETROL_LEVEL_FRACTION", "h,f32->", car, Racer.fuel)
    try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", car, Racer.car_god)
end
function Racer.free_riders()
    for _, r in Racer.riders do
        if alive(r.ped) then
            -- whoever still sits in a burnt-out car dies there: beside it first
            local _, inside = try("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", r.ped, false)
            local ok, car = try("PED::GET_VEHICLE_PED_IS_USING", "h->h", r.ped)
            if inside == true and ok and alive(car) and N("ENTITY::IS_ENTITY_DEAD", "h->b", car) == true then
                local x, y, z = N("ENTITY::GET_ENTITY_COORDS", "h,b->v3", car, true)
                try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", r.ped, x + 4, y + 4, z + 0.8, false, false, false, 0.0)
            end
            soft("FIRE::STOP_ENTITY_FIRE", "h->", r.ped)
            try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", r.ped, r.god)
        end
    end
    table.clear(Racer.riders)
end

local function prepare_car(car: string)
    full_tank(car)
    soft("VEHICLE::_SET_VEHICLE_DEFORMATION_SCALE", "h,f32->", car, TUNE.dents)
    soft("VEHICLE::SET_VEHICLE_FRICTION_OVERRIDE", "h,f32->", car, TUNE.friction)
    soft("VEHICLE::SET_VEHICLE_TYRES_CAN_BURST", "h,b->", car, false)
    soft("VEHICLE::SET_VEHICLE_STRONG", "h,b->", car, TUNE.strong > 0)
    soft("VEHICLE::SET_VEHICLE_HAS_STRONG_AXLES", "h,b->", car, TUNE.strong > 0)
    try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", car, TUNE.god == 1 and TUNE.real <= 0)
    try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", me(), TUNE.god == 1)
end

----------------------------------------------------------------------------
-- Rivals
----------------------------------------------------------------------------

local function wait_frames(n: number, mine: number): boolean
    for _ = 1, n do
        WAIT(0)
        if on and run == mine and not Racer.cut() then
            environment(false)
        end
        if run ~= mine then
            return false
        end
    end
    return true
end

-- Keeps the driver's hands and wheels busy along the track; the real line and speed come from hold_line below.
local function order(r: Rival)
    r.task_t = 0
    local x, y, z = track_at(r.s + math.max(r.v * TUNE.look_s, TUNE.look_min), r.want_lat)
    soft("VEHICLE::_ALLOW_AUTOPILOT_FOR_VEHICLE", "h,b->", r.car, true)
    soft("VEHICLE::_SET_AUTOPILOT_ACTIVE", "h,b->", r.car, true)
    soft("TASK::_REQUEST_AUTOPILOT_DRIVE_FLAG", "h,b->", r.car, true)
    soft("TASK::_TASK_VEHICLE_AUTOPILOT_TO_COORD", "h,i32,v3,f32,u32->", r.car, 3, x, y, z, TUNE.top_v, 0)
end

-- A bump against a railing must not throw a car: it can't shoot up, and it turns itself upright again.
local function steady(car: string, s: number)
    if TUNE.steady <= 0 then
        return
    end
    local vx, vy, vz = vel(car)
    local v = math.sqrt(vx * vx + vy * vy)
    if v < 6 then
        return
    end
    local _, _, z1 = track_at(s, 0)
    local _, _, z2 = track_at(s + 12, 0)
    local slope = (z2 - z1) / 12
    local most = math.max(slope, 0) * v + 1.8
    if vz > most then
        try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, vx, vy, vz + (most - vz) * TUNE.steady)
    end
    local _, wheels = try("VEHICLE::IS_VEHICLE_ON_ALL_WHEELS", "h->b", car)
    if wheels == true then
        return
    end
    local ok, pitch, roll = try("ENTITY::GET_ENTITY_ROTATION", "h,i32->v3", car, 2)
    local ok2, _, _, wz = try("ENTITY::GET_ENTITY_ROTATION_VELOCITY", "h->v3", car)
    if ok and ok2 then
        local h = heading(car)
        local dp, dr = -(pitch - math.atan(slope)) * 5, -roll * 5
        dp, dr = math.clamp(dp, -3, 3) * TUNE.steady, math.clamp(dr, -3, 3) * TUNE.steady
        try("ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->", car, math.cos(h) * dp - math.sin(h) * dr, math.sin(h) * dp + math.cos(h) * dr, math.clamp(wz, -1.5, 1.5))
    end
end

-- A shallow bump against a railing slides along it: the game snags the car and takes its speed away at once.
-- Head-on hits stay as they are. Gives the new speed, or nil when nothing was done.
local Rail = {} :: { [string]: { x: number, y: number, t: number, n: number, at: number } }
local function slide(car: string, at: At, free: boolean): number?
    local vx, vy, vz = vel(car)
    local m = Rail[car]
    if m == nil or clock - m.t > 0.3 then
        Rail[car] = { x = vx, y = vy, t = clock, n = 0, at = -10 }
        return nil
    end
    local along, across = m.x * at.dx + m.y * at.dy, m.x * at.dy - m.y * at.dx
    local lost = math.sqrt(m.x * m.x + m.y * m.y) - math.sqrt(vx * vx + vy * vy)
    m.x, m.y, m.t = vx, vy, clock
    if TUNE.slide <= 0 or not free or lost < 3 or along < 15 or math.abs(across) > along * 0.58 then
        return nil
    end
    if vx * at.dx + vy * at.dy < along * 0.15 then
        return nil -- stopped dead: a pole or a wall head-on, no railing
    end
    m.n = if clock - m.at < 0.5 then m.n + 1 else 1
    m.at = clock
    if m.n > 4 then
        return nil -- something solid in the way
    end
    local inward = if at.lat > 0 then -1 else 1
    if m.n > 1 then
        local x, y, z = pos(car)
        try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", car, x + at.dy * inward * 0.8, y - at.dx * inward * 0.8, z + 0.05, false, false, false, 0.0)
    end
    local go = math.max(along * TUNE.slide, vx * at.dx + vy * at.dy)
    local nx, ny = at.dx * go + at.dy * inward * 3, at.dy * go - at.dx * inward * 3
    try("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", car, 0.0, 0.0, math.atan2(-nx, ny), 2, true)
    try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, nx, ny, math.min(vz, 0.5))
    try("ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->", car, 0.0, 0.0, 0.0)
    m.x, m.y = nx, ny
    return go
end

-- Steers a car to a place across the road at a speed, always inside the walls.
local function hold_line(car: string, at: At, want_v: number, want_lat: number, dt: number)
    local vx, vy, vz = vel(car)
    local v = math.sqrt(vx * vx + vy * vy)
    want_v = math.min(want_v, corner_v(at.s))
    -- The road's direction a moment ahead, so bends are taken early enough.
    local _, _, _, road_h, half = track_at(at.s + v * 0.2, 0)
    half = math.min(half, at.half)
    local room = math.max(half - 1.5, 0.5)
    local dx, dy = -math.sin(road_h), math.cos(road_h)
    local along = vx * dx + vy * dy
    local most = math.clamp(0.17 * v, 1, 8)
    local across = math.clamp((math.clamp(want_lat, -room, room) - at.lat) * 1.5, -most, most)
    local go = if along < want_v then math.min(along + TUNE.push * dt, want_v) else math.max(along - TUNE.brake * dt, want_v)
    local tx, ty = dx * go + dy * across, dy * go - dx * across
    local k = math.min(7 * dt, 1)
    -- Speed along the road at once, the sideways part softly.
    local side_now = vx * dy - vy * dx
    local side = side_now + (across - side_now) * k
    try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, dx * go + dy * side, dy * go - dx * side, vz - 2.5 * dt)
    local ok, wx, wy = try("ENTITY::GET_ENTITY_ROTATION_VELOCITY", "h->v3", car)
    if ok then
        local err = turn_between(math.atan2(-tx, ty), heading(car))
        try("ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->", car, wx, wy, math.clamp(err * 5, -2.4, 2.4))
    end
end

-- Rivals: the same job as hold_line, but driven. They look at a point ahead, wind the turn on and off, can only bend so
-- hard, and in a hard bend the tail comes out.
local Drive = {} :: { [string]: { t: number, v: number, turn: number, push: number, out: number, spin: number } }
local function drive_line(r: Rival, at: At, want_v: number, want_lat: number, dt: number)
    local car = r.car
    local vx, vy, vz = vel(car)
    local v = math.sqrt(vx * vx + vy * vy)
    local way = math.atan2(-vx, vy)
    local err_road = turn_between(math.atan2(-at.dx, at.dy), way)
    if TUNE.rival_drive <= 0 or v < 9 or math.abs(err_road) > 0.9 or math.abs(at.lat) > at.half + 0.5 then
        Drive[car] = nil
        hold_line(car, at, want_v, want_lat, dt) -- off line or crawling: straight back
        return
    end
    local m = Drive[car]
    if m == nil or clock - m.t > 0.3 then
        m = { t = clock, v = v, turn = 0.0, push = 0.0, out = turn_between(heading(car), way), spin = 0.0 }
        Drive[car] = m
    end
    m.t = clock
    want_v = math.min(want_v, corner_v(at.s))
    -- Gas and brakes come on over a moment.
    local base = if m.v > v and m.v - v < 1.5 then m.v else v
    local push = math.clamp((want_v - base) * 4, -TUNE.brake, TUNE.push)
    m.push += math.clamp(push - m.push, -TUNE.rival_jolt * dt, TUNE.rival_jolt * dt)
    local go = math.max(base + m.push * dt, 0)
    m.v = go
    -- Towards the point ahead where it wants to be.
    local look = math.clamp(v * 0.5, 9, 28)
    local _, _, _, _, half = track_at(at.s + look, 0)
    local room = math.max(math.min(half, at.half) - 1.5, 0.5)
    local most = math.clamp(0.17 * v, 1, 8) * look / v * 1.6 -- changes lanes no quicker than before
    local lat = math.clamp(want_lat, -room, room)
    lat = math.clamp(lat, at.lat - most, at.lat + most)
    local px, py = track_at(at.s + look, math.clamp(lat, -room, room))
    local x, y = pos(car)
    local err = turn_between(math.atan2(-(px - x), py - y), way)
    local far = math.max(math.sqrt((px - x) ^ 2 + (py - y) ^ 2), 5)
    local limit = math.min(TUNE.rival_grip / v, 1.6)
    local turn = math.clamp(2 * v * math.sin(err) / far, -limit, limit)
    m.turn += math.clamp((turn - m.turn) * 12, -TUNE.rival_soft, TUNE.rival_soft) * dt
    way += m.turn * dt
    try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, -math.sin(way) * go, math.cos(way) * go, vz - 2.5 * dt)
    -- The nose: along the way it goes, further in when the bend is hard. Some drivers slide more than others.
    local hard = math.clamp((math.abs(m.turn) * v - 11) / 14, 0, 1)
    local out = math.rad(TUNE.rival_slide) * (0.7 + 0.2 * (r.id % 4)) * hard * (if m.turn > 0 then 1 else -1)
    m.out += (out - m.out) * math.min(5 * dt, 1)
    local ok, wx, wy = try("ENTITY::GET_ENTITY_ROTATION_VELOCITY", "h->v3", car)
    if ok then
        local spin = math.clamp(m.turn + turn_between(way + m.out, heading(car)) * 6, -2.4, 2.4)
        m.spin += math.clamp(spin - m.spin, -14 * dt, 14 * dt)
        try("ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->", car, wx, wy, m.spin)
    end
end

local function count_role(role: string): number
    local n = 0
    for _, r in rivals do
        n += if r.role == role then 1 else 0
    end
    return n
end

local function set_mode(r: Rival, mode: string)
    r.mode, r.t = mode, 0
end

-- Out of sight, under the ground.
local function hide(e: string)
    local x, y, z = pos(e)
    try("ENTITY::SET_ENTITY_VISIBLE", "h,b,b->", e, false, false)
    try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", e, false, false, false)
    try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", e, x, y, z - 60, false, false, false, 0.0)
    try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", e, true)
end
-- No traffic between these places on the route: a car is about to be put there.
function Traffic.clear(from: number, to: number)
    for e, c in Traffic.list do
        local s = c.s + c.v * (clock - c.t)
        if s > from and s < to then
            if alive(e) then
                hide(e)
            end
            Traffic.list[e] = nil
        end
    end
end
-- Puts a rival on the track in its role: racers ahead, chasers behind, at about your speed.
local function bring(r: Rival, role: string)
    if role == "chase" and here.s < 90 then
        role = "race"
    end
    r.role = role
    local s = if role == "race" then here.s + 60 + math.random() * 35 else here.s - 45 - math.random() * 20
    s = math.min(s, TRACK_M - 20)
    for _ = 1, 6 do -- not into another car
        for _, o in rivals do
            if o ~= r and math.abs(o.s - s) < 14 then
                s += if role == "race" then 15 else -15
            end
        end
    end
    s = math.clamp(s, 5, TRACK_M - 5)
    local _, _, _, _, half = track_at(s, 0)
    local lat = (math.random() * 2 - 1) * math.max(half - 2.5, 0)
    local x, y, z, h = track_at(s, lat)
    local go = math.clamp(your_v + (if role == "race" then -3 else 9), TUNE.min_v, TUNE.top_v)
    go = math.min(go, corner_v(s))
    Traffic.clear(s - 15, s + 35)
    place(r.car, x, y, z, h, go)
    r.s, r.lat, r.want_lat, r.v, r.v_slow = s, lat, lat, go, go
    r.peak, r.nose, r.met_at = 0, false, -100
    r.gap = 22 + 24 * math.max(count_role("race") - 1, 0) -- how far ahead of you it runs; shrinks while you chase it
    r.stuck, r.off, r.placed_at, r.touching, r.loose_until = 0, 0, clock, false, clock
    r.hp = math.max(r.hp, TUNE.hp * 0.7)
    look_again(r.car)
    set_mode(r, if role == "race" then "run" else "follow")
    order(r)
end

local function next_role(): string
    return if count_role("race") < TUNE.racers then "race" else "chase"
end

-- The crew: cars with their drivers, made ready while the screen is black. In a race at 200 km/h new drivers don't appear
-- in time, the game never deletes a car a script made, and it refuses new ones after about 90. So the same pairs are used
-- all the time: a wreck goes out of sight under the ground, is repaired there and comes back as another rival.
type Pair = { car: string, ped: string, model: string, since: number, fixed: boolean }
local crew: { Pair } = {}
local spare: { { car: string, model: string } } = {} -- hidden cars of earlier runs, without a driver

local function dead(e: string): boolean
    local ok, d = try("ENTITY::IS_ENTITY_DEAD", "h->b", e)
    return not ok or d == true
end

-- Looks only: 1 = side windows gone, 2 = bonnet, a door and the rear window too, 3 = a wreck. Until the next repair().
-- Doors: 0 and 2 left, 1 and 3 right, 4 bonnet, 5 boot. Windows 0 to 7.
local Broken = { stage = {} :: { [string]: number } }
function Broken.show(car: string, stage: number, side: number)
    local was = Broken.stage[car] or 0
    if TUNE.broken ~= 1 or stage <= was then
        return
    end
    Broken.stage[car] = stage
    local s = if side > 0 then 1 else 0
    local windows, doors = { s, s + 2 }, {}
    if stage == 2 then
        windows, doors = { s, s + 2, 7 }, { 4, s }
    elseif stage == 3 then
        windows, doors = { 0, 1, 2, 3, 4, 5, 6, 7 }, { 0, 1, 2, 3, 4, 5 }
    end
    for _, w in windows do
        soft("VEHICLE::SMASH_VEHICLE_WINDOW", "h,i32->", car, w)
    end
    for _, d in doors do
        soft("VEHICLE::SET_VEHICLE_DOOR_BROKEN", "h,i32,b->", car, d, false)
    end
    local m = seen_health[car] -- lost parts count as damage for the game: look away for a moment
    if m ~= nil then
        m.from = clock + 0.3
    end
end

local function repair(car: string)
    Broken.stage[car] = nil
    soft("FIRE::STOP_ENTITY_FIRE", "h->", car)
    try("VEHICLE::SET_VEHICLE_FIXED", "h->", car)
    soft("ENTITY::SET_ENTITY_RENDER_SCORCHED", "h,b->", car, false)
    soft("VEHICLE::RESET_VEHICLE_WHEELS", "h,b->", car, true)
    try("ENTITY::SET_ENTITY_HEALTH", "h,i32,h->", car, 1000, me())
    try("VEHICLE::SET_VEHICLE_ENGINE_HEALTH", "h,f32->", car, 1.0) -- 0 to 1 in this game
    soft("VEHICLE::SET_VEHICLE_BODY_HEALTH", "h,f32->", car, 1.0)
    look_again(car)
end

local function remove_ped(ped: string)
    if alive(ped) then
        local b = buffer.create(16)
        buffer.writestring(b, 0, ped)
        try("ENTITY::DELETE_ENTITY", "buf->", b)
    end
end

local function let_go(r: any)
    if not alive(r.car) then
        remove_ped(r.ped)
        return
    end
    hide(r.car)
    repair(r.car)
    if alive(r.ped) and not dead(r.ped) then
        try("ENTITY::SET_ENTITY_VISIBLE", "h,b,b->", r.ped, false, false)
        table.insert(crew, { car = r.car, ped = r.ped, model = r.model, since = clock, fixed = true })
    else
        remove_ped(r.ped)
        table.insert(spare, { car = r.car, model = r.model })
    end
end

-- Everything this script or an earlier run of it left behind. Drivers are used again: new ones don't always come.
local old_drivers: { string } = {}
local function find_hidden()
    crew, spare, old_drivers = {}, {}, {}
    local x, y, z = pos(me())
    local left = 0
    for e in near(1, x, y, z, 6000.0, DRIVER, 600) do
        -- ours are hidden; one you can see belongs to the game
        if e ~= me() and N("ENTITY::IS_ENTITY_A_MISSION_ENTITY", "h->b", e) == true and N("ENTITY::IS_ENTITY_VISIBLE", "h->b", e) ~= true then
            if not dead(e) and #old_drivers < TUNE.crew then
                table.insert(old_drivers, e)
            else
                remove_ped(e)
                left += 1
            end
        end
    end
    for _, m in MODELS do
        for e in near(2, x, y, z, 6000.0, m, 400) do
            if N("ENTITY::IS_ENTITY_VISIBLE", "h->b", e) ~= true then
                table.insert(spare, { car = e, model = m })
            end
        end
    end
end

local function new_ones(kind: number, x: number, y: number, z: number, model: string, seen: { [string]: boolean }): { string }
    local list = {}
    for e in near(kind, x, y, z, 45.0, model, 200) do
        if not seen[e] then
            seen[e] = true
            try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", e, true, true)
            table.insert(list, e)
        end
    end
    return list
end

-- Cars and drivers asked for by number: VISE says which one is ours, so nothing that belongs to the game is taken. Older versions of VISE can't; then the search above does it.
local Spawns = { exact = nil :: boolean?, list = {} :: { { id: number, kind: number, model: string } } }
function Spawns.ask(kind: number, model: string, x: number, y: number, z: number, h: number): any
    local what = if kind == 1 then "VISE::_CREATE_PED" else "VISE::_CREATE_VEHICLE"
    if Spawns.exact ~= false then
        local ok, id = try(what .. "_TRACKED", "u64,v3,f32->u32", model, x, y, z, h)
        Spawns.exact = ok
        if ok then
            if id ~= 0 then
                table.insert(Spawns.list, { id = id, kind = kind, model = model })
            end
            return id
        end
        log("no exact spawns in this VISE, searching instead")
    end
    local _, got = try(what, "u64,v3,f32->i32", model, x, y, z, h)
    return got
end
function Spawns.waiting(kind: number): number
    local n = 0
    for _, q in Spawns.list do
        n += if q.kind == kind then 1 else 0
    end
    return n
end
-- Those that have arrived since the last time.
function Spawns.take(): { { e: string, kind: number, model: string } }
    local got = {}
    for i = #Spawns.list, 1, -1 do
        local q = Spawns.list[i]
        local ok, state, e = try("VISE::_CREATE_RESULT", "u32->i32,h", q.id)
        if not ok or state ~= 1 then -- 1: still on its way
            table.remove(Spawns.list, i)
            try("VISE::_CREATE_RELEASE", "u32->", q.id)
            if ok and state == 2 and alive(e) then
                try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", e, true, true)
                table.insert(got, { e = e, kind = q.kind, model = q.model })
            end
        end
    end
    return got
end
-- Came too late or wasn't needed any more: cars to the garage, drivers away.
function Spawns.tidy()
    if #Spawns.list > 0 then
        for _, g in Spawns.take() do
            if g.kind == 1 then
                remove_ped(g.e)
            else
                hide(g.e)
                table.insert(spare, { car = g.e, model = g.model })
            end
        end
    end
end

-- Fills the crew up. Needs a standing player and about two seconds, so only with the screen black.
local function ready_crew(mine: number): boolean
    local need = TUNE.crew - #crew - #rivals - #wrecks
    if need <= 0 then
        return true
    end
    local x, y, z = track_at(here.s + 25, 0)
    local cars: { { car: string, model: string } } = {}
    while #cars < need and #spare > 0 do
        local c = table.remove(spare) :: any
        if alive(c.car) then
            repair(c.car)
            table.insert(cars, c)
        end
    end
    local seen_c, seen_p = {}, {}
    if Spawns.exact == nil then -- an order for nothing tells whether this VISE can
        Spawns.exact = try("VISE::_CREATE_RESULT", "u32->i32,h", 0)
    end
    if not Spawns.exact then
        for _, m in MODELS do
            new_ones(2, x, y, z, m, seen_c)
        end
        new_ones(1, x, y, z, DRIVER, seen_p)
    end
    for i = #cars + 1, need do
        local cx, cy, cz, ch = track_at(here.s + 10 + 6 * i, if i % 2 == 0 then 3 else -3)
        Spawns.ask(2, MODELS[i % #MODELS + 1], cx, cy, cz + 0.6, ch)
    end
    local answers = {}
    local function ask(i: number, lat: number)
        local px, py, pz, ph = track_at(here.s + 12 + 3 * i, lat)
        table.insert(answers, tostring(Spawns.ask(1, DRIVER, px, py, pz + 0.8, ph)))
    end
    local peds = {}
    while #peds < need and #old_drivers > 0 do
        local p = table.remove(old_drivers) :: string
        if alive(p) and not dead(p) then
            seen_p[p] = true
            table.insert(peds, p)
        end
    end
    for i = #peds + 1, need do
        ask(i, 0)
    end
    for round = 1, 36 do
        if #peds >= need and #cars >= need then
            break
        end
        if round % 9 == 0 then
            for i = 1, need - #peds - Spawns.waiting(1) do
                ask(i, if round % 2 == 0 then 2 else -2)
            end
        end
        if not wait_frames(5, mine) then
            return false
        end
        for _, g in Spawns.take() do
            if g.kind == 1 then
                table.insert(peds, g.e)
            else
                hide(g.e)
                table.insert(cars, { car = g.e, model = g.model })
            end
        end
        if not Spawns.exact then
            for _, m in MODELS do
                for _, e in new_ones(2, x, y, z, m, seen_c) do
                    hide(e)
                    table.insert(cars, { car = e, model = m })
                end
            end
            for _, e in new_ones(1, x, y, z, DRIVER, seen_p) do
                table.insert(peds, e)
            end
        end
        if #peds >= need and #cars >= need then
            break
        end
    end
    for i = 1, math.min(#cars, #peds, need) do
        local ped, car = peds[i], cars[i].car
        try("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, true)
        try("PED::_BLOCK_PED_CLEANUP_FOR_TIME", "h,f32->", ped, 7200.0)
        try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", ped, true) -- survives its wrecks, to be used again
        for _, n in { "ABILITY", "AGGRESSIVENESS", "RACING_MODIFIER" } do
            try("PED::SET_DRIVER_" .. n, "h,f32->", ped, 1.0)
        end
        try("PED::SET_PED_INTO_VEHICLE", "h,h,i32->", ped, car, -1)
        try("ENTITY::SET_ENTITY_VISIBLE", "h,b,b->", ped, false, false)
        table.insert(crew, { car = car, ped = ped, model = cars[i].model, since = clock, fixed = true })
    end
    for i = math.min(#cars, need) + 1, #peds do
        remove_ped(peds[i])
    end
    return true
end

-- One more rival out of the crew. False when none is ready.
local function add_rival(): boolean
    for i, k in crew do
        if not alive(k.car) or not alive(k.ped) or dead(k.ped) then
            table.remove(crew, i)
            let_go(k)
            return false
        end
        if clock - k.since > 1 then
            if dead(k.car) then
                repair(k.car)
                k.since = clock
            else
                table.remove(crew, i)
                next_id += 1
                local r: Rival = {
                    id = next_id, model = k.model, car = k.car, ped = k.ped, role = "", mode = "run", t = 0, task_t = 0,
                    s = here.s, lat = 0, want_lat = 0, gap = 20, v = 0, v_slow = 0, hp = TUNE.hp, touching = false, rel = 0,
                    your_part = 0, its_part = 0, hit_at = -100, side = 1, loose_until = 0, dead_at = 0, credit = false,
                    peak = 0, nose = false, met_at = -100,
                    blown = false, stuck = 0, off = 0, placed_at = clock, behind = 0, hurt_at = -100, flee_until = 0,
                    touch_for = 0, said = false, dropped = 0, dropped_at = -100,
                    wander = 0, wander_to = 0, pace = 0, mood = "steady", mood_until = 0, pick_at = 0, slot = 1, beside = 1, how = "",
                }
                repair(r.car)
                full_tank(r.car)
                soft("VEHICLE::_SET_VEHICLE_DEFORMATION_SCALE", "h,f32->", r.car, TUNE.dents)
                soft("VEHICLE::SET_VEHICLE_STRONG", "h,b->", r.car, TUNE.strong > 0)
                soft("VEHICLE::SET_VEHICLE_HAS_STRONG_AXLES", "h,b->", r.car, TUNE.strong > 0)
                soft("VEHICLE::SET_VEHICLE_WHEELS_CAN_BREAK", "h,b->", r.car, false)
                soft("VEHICLE::SET_VEHICLE_WHEELS_CAN_BREAK_OFF_WHEN_BLOW_UP", "h,b->", r.car, false)
                try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", r.car, false)
                try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", r.car, true, true, true)
                try("ENTITY::SET_ENTITY_VISIBLE", "h,b,b->", r.car, true, false)
                try("ENTITY::SET_ENTITY_VISIBLE", "h,b,b->", r.ped, true, false)
                try("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", r.car, true, true, false)
                soft("VEHICLE::SET_VEHICLE_IS_RACING", "h,b->", r.car, true)
                soft("AUDIO::SET_HORN_ENABLED", "h,b->", r.car, TUNE.horn > 0)
                soft("VEHICLE::SET_VEHICLE_FRICTION_OVERRIDE", "h,f32->", r.car, TUNE.friction)
                local role = next_role()
                table.insert(rivals, r)
                bring(r, role)
                return true
            end
        end
    end
    return false
end

local function time_scale(s: number)
    try("MISC::SET_TIME_SCALE", "f32->", s)
end

local function camera_off()
    if cam ~= nil then
        try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
        try("CAMERA::DESTROY_CAM", "i32,b->", cam, false)
        Look.till = clock + TUNE.forward
    end
    cam, cam_on = nil, nil
end

-- How a takedown is filmed. Each time another mix: when time slows down, stops or runs on, where the camera cuts, and from where it looks.
-- The race goes on meanwhile: your car keeps its lane by itself and can't be hurt.
local View = (function()
    local M = { on = false, scale = 1.0, secs = 0.0, at = -1.0 }
    -- Seconds and speed of time, one after the other. 0.03 is as good as standing still.
    local TAKES = {
        { { 0.5, 0.5 }, { 0.8, 0.12 }, { 1.3, 0.4 } },
        { { 0.4, 0.3 }, { 0.6, 0.03 }, { 1.0, 0.45 }, { 0.9, 0.22 } },
        { { 1.2, 0.35 }, { 0.6, 0.03 }, { 1.0, 0.5 } },
        { { 0.5, 0.6 }, { 0.35, 0.03 }, { 0.6, 0.5 }, { 0.35, 0.03 }, { 1.0, 0.45 } },
        { { 1.6, 0.2 }, { 1.2, 0.45 } },
        { { 0.5, 0.15 }, { 0.8, 0.6 }, { 1.0, 0.14 }, { 0.6, 0.5 } },
        { { 0.9, 0.5 }, { 1.4, 0.15 }, { 0.8, 0.45 } },
    }
    local beats: { any } = {}
    local n, next_at, shot_at, last_take, last_shot = 0, 0.0, 0.0, 0, ""
    local shot: any = nil

    -- Every angle: where the camera is and how wide it looks. q: seconds since the cut. s: what was drawn by lot for this shot.
    -- a: ahead of the wreck in the direction it was going, b: to the right, c: up.
    local function off(r: Rival, a: number, b: number, c: number): (number, number, number)
        local x, y, z = pos(r.car)
        local h = r.v_slow
        return x - math.sin(h) * a + math.cos(h) * b, y + math.cos(h) * a + math.sin(h) * b, z + c
    end
    local SHOTS: { [string]: any } = {
        beside = function(r: Rival, q: number, s: any) -- gliding along with it
            local x, y, z = off(r, 6.5 - 1.6 * q * s.way, s.side * 4.5, s.up)
            return x, y, z, 55
        end,
        close = function(r: Rival, q: number, s: any) -- almost on the metal
            local x, y, z = off(r, s.way * (2.6 - 1.4 * q), s.side * 3.3, 0.4 + 0.3 * q)
            return x, y, z, 64
        end,
        behind = function(r: Rival, q: number, s: any)
            local x, y, z = off(r, -7.5 + 1.5 * q, s.side * 1.4, 0.7 + s.up * 0.4)
            return x, y, z, 58
        end,
        front = function(r: Rival, q: number, s: any) -- it tumbles towards you
            local x, y, z = off(r, 9.5 - 1.8 * q, s.side * 1.2, 0.45)
            return x, y, z, 44
        end,
        above = function(r: Rival, q: number, s: any)
            local x, y, z = off(r, -4 + 3 * q, s.side * 3.0, 7.5 - q)
            return x, y, z, 50
        end,
        orbit = function(r: Rival, q: number, s: any) -- around it, best while time stands still
            local a = s.way * (0.9 - 0.95 * q)
            local x, y, z = off(r, math.sin(a) * 6.2, s.side * math.cos(a) * 6.2, 0.9 + s.up * 0.5)
            return x, y, z, 52
        end,
        roadside = function(_: Rival, q: number, s: any) -- stands still by the road, turns after it
            return s.x, s.y, s.z, 48 - 6 * q
        end,
        far = function(_: Rival, q: number, s: any) -- long lens from far up the road
            return s.x, s.y, s.z + 1.0, 24 - 3 * q
        end,
    }
    local NAMES = { "beside", "close", "behind", "front", "above", "orbit", "roadside", "far" }

    local function draw_lots(name: string, r: Rival, left: number): any
        local s: any = { name = name, side = if math.random() < 0.6 then cam_side else -cam_side, way = if math.random() < 0.5 then 1 else -1, up = 0.4 + math.random() * 1.6 }
        if name == "roadside" or name == "far" then
            local vx, vy = vel(r.car)
            local goes = math.sqrt(vx * vx + vy * vy) * left * 0.35 -- how far it will still get in this shot
            local _, _, _, _, half = track_at(r.s, 0)
            s.x, s.y, s.z = track_at(r.s + (if name == "far" then 30 else 7) + goes, s.side * half * (if name == "far" then 0.3 else 0.8))
            s.z += 0.5 + s.up * 0.5
        end
        return s
    end
    local FIXED = { roadside = true, far = true } -- the camera stands still
    -- Is something between the camera and the wreck? Its own lost parts, right next to it, don't count.
    local function hidden(cx: number, cy: number, cz: number, x: number, y: number, z: number): boolean
        local hx, hy, hz = probe(cx, cy, cz, x, y, z + 0.3, 17) -- low, or it burns behind a wall with only its roof in sight
        return hx ~= nil and (hx - x) ^ 2 + (hy - y) ^ 2 + (hz - z - 0.3) ^ 2 > 2.8 * 2.8
    end
    -- Is a car about to drive into a camera that stands still?
    local function run_over(car: string, x: number, y: number): boolean
        local bx, by = pos(car)
        local vx, vy = vel(car)
        local d = math.sqrt((bx - x) ^ 2 + (by - y) ^ 2)
        local comes = ((x - bx) * vx + (y - by) * vy) / math.max(d, 0.1) * M.scale -- how fast it comes closer
        return comes > 2 and d < 4 + comes * 0.12
    end
    -- Nothing solid between the camera and the wreck, now and in a moment.
    local function clear(r: Rival, s: any): boolean
        local x, y, z = pos(r.car)
        local vx, vy = vel(r.car)
        for _, q in { 0.0, 0.8, 1.6 } do
            local cx, cy, cz = SHOTS[s.name](r, q, s)
            if FIXED[s.name] then -- the wreck comes by at about a third of its speed
                x, y = x + vx * 0.25 * q, y + vy * 0.25 * q
            end
            if hidden(cx, cy, cz, x, y, z) or probe(cx, cy, cz + 0.5, cx, cy, cz - 0.25, 17) ~= nil then
                return false
            end
        end
        return true
    end
    local function pick(r: Rival, wish: string?, left: number, rides: boolean?) -- rides: only shots that move along
        for try_n = 1, 9 do
            local name = if try_n == 1 and wish ~= nil then wish else NAMES[math.random(#NAMES)]
            if name ~= last_shot and not (rides and FIXED[name]) then
                local s = draw_lots(name, r, left)
                if clear(r, s) then
                    shot, shot_at, last_shot = s, clock, name
                    return
                end
            end
        end
        shot, shot_at, last_shot = draw_lots("beside", r, left), clock, "beside"
        shot.side = cam_side
    end

    function M.follow()
        local r = cam_on
        if cam == nil or r == nil or shot == nil or not alive(r.car) then
            return
        end
        local tx, ty, tz = pos(r.car)
        local q, x, y, z, wide, e = 0.0, 0.0, 0.0, 0.0, 0.0, 0.0
        for look = 1, 2 do
            q = clock - shot_at
            e = if q < 1.2 then q else 1.2 + 0.8 * (1 - math.exp((1.2 - q) / 0.8)) -- the glide comes to rest slowly
            x, y, z, wide = SHOTS[shot.name](r, e, shot)
            if look == 2 or q < 0.35 then
                break
            end
            -- Another angle when a wall gets in between, or before a car drives into the camera.
            shot.hidden = if hidden(x, y, z, tx, ty, tz) then (shot.hidden or 0) + 1 else 0
            local close = false
            if FIXED[shot.name] then
                close = run_over(r.car, x, y) or run_over(you :: string, x, y)
                for _, o in rivals do
                    close = close or alive(o.car) and run_over(o.car, x, y)
                end
            end
            if not (shot.hidden > 2 or close) then
                break
            end
            pick(r, nil, math.max((slow_until or clock) - clock, 0.3), true)
        end
        local _, _, ground = probe(x, y, math.max(z, tz) + 1.2, x, y, z - 1)
        local lift = if ground ~= 0 then math.max(ground + 0.45 - z, 0) else 0 -- never in the ground on a slope
        shot.lift = if shot.old then shot.lift + (lift - shot.lift) * 0.35 else lift
        local shake = 0.03 * M.scale
        move_cam(x + math.sin(clock * 31) * shake, y + math.sin(clock * 27) * shake, z + shot.lift + math.sin(clock * 37) * shake, tx, ty, tz + 0.3, shot.old ~= true)
        shot.old = true
        try("CAMERA::SET_CAM_FOV", "i32,f32->", cam, wide - 1.5 * e)
    end
    local function beat()
        n += 1
        local b = beats[n]
        next_at += b[1]
        local r = cam_on
        if cam == nil or r == nil then
            return
        end
        local still = b[2] < 0.05
        if n == 1 then
            pick(r, nil, b[1])
        elseif still then
            if clock - shot_at > 0.8 and math.random() < 0.6 then
                pick(r, "orbit", b[1])
            end
        elseif n < #beats and clock - shot_at > 0.8 and math.random() < 0.7 then
            pick(r, nil, b[1])
        end
    end
    -- far_off: no camera on the wreck, only a short moment of slow motion.
    function M.begin(far_off: boolean)
        beats, M.secs, n, M.on, shot = {}, 0, 0, true, nil
        if far_off then
            beats = { { TUNE.slow_s * 0.7, TUNE.slow } }
        else
            local t = math.random(#TAKES)
            if t == last_take then
                t = t % #TAKES + 1
            end
            last_take = t
            for _, b in TAKES[t] do
                table.insert(beats, { b[1] * (0.85 + math.random() * 0.4), if b[2] < 0.05 then b[2] else b[2] * (0.85 + math.random() * 0.3) })
            end
        end
        table.insert(beats, { 0.3, 1.0 }) -- time is back to normal before the camera is
        for _, b in beats do
            M.secs += b[1]
        end
        next_at, M.scale = clock, 1
        slow_until = clock + M.secs
        safe_until = math.max(safe_until, clock + M.secs + 1.2)
    end
    function M.step()
        if not M.on or M.at == clock then -- once a frame
            return
        end
        M.at = clock
        while n < #beats and clock >= next_at do
            beat()
        end
        local want = beats[n][2]
        if math.abs(want - M.scale) > 0.004 then
            M.scale += (want - M.scale) * 0.45 -- time brakes and picks up, it doesn't jump
            time_scale(M.scale)
        end
        M.follow()
    end
    function M.stop()
        M.on, M.scale, shot = false, 1, nil
    end
    return M
end)()

local function takedown_view(r: Rival)
    local x, y = pos(you :: string)
    local bx, by = pos(r.car)
    local far_off = TUNE.cam ~= 1 or clock - last_cut < TUNE.cam_gap_s or (bx - x) ^ 2 + (by - y) ^ 2 > 100 * 100
    if far_off and cam ~= nil then
        return -- another one while the camera is on a wreck: that shot goes on
    end
    if not far_off then
        camera_off()
        last_cut = clock
        pcall(function()
            cam = N("CAMERA::CREATE_CAMERA", "u32,b->i32", vise.joaat("DEFAULT_SCRIPTED_CAMERA"), true)
            cam_on = r
        end)
    end
    View.begin(far_off)
    View.step()
    if cam ~= nil then
        pcall(function()
            N("CAMERA::SET_CAM_ACTIVE", "i32,b->", cam, true)
            N("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
        end)
    end
end

local function takedown_view_end()
    View.stop()
    if slow_until ~= nil then
        slow_until = nil
        time_scale(1.0)
    end
    camera_off()
end

-- The game's large title in the middle of the screen, as at the start of its own races.
-- The game shows notices one after the other. Here the newest always wins: the one before it is taken away first.
local shown: number? = nil
local function show_now(kind: string, text: string, below: string?, seconds: number)
    if shown ~= nil then
        pcall(vise.gameui.cancel, shown) -- already over: nothing happens
        shown = nil
    end
    local ok, id, why = pcall(GameUI.notice, kind, text, below, { seconds = seconds })
    if ok and type(id) == "number" then
        shown = id
    else
        log("no notice: " .. tostring(if ok then why else id))
    end
end
-- Our own moving banners. Good ones: two copies of the icon slide together, the words spin in and jiggle, the icon flashes. Light ones: the icon
-- turns around, the words land on top of it. Bad ones: the letters fly in one by one like a wave, the icon pops up on the right.
-- At the end all of it is squashed flat. The sounds are your own files, see road_rage/sounds/README.txt. Without them the banners are silent.
-- Every picture is given back when the script goes: otherwise each reload keeps another copy until the game has no room left.
local Held = { keys = {} :: { [string]: boolean } }
function Held.load(path: string, name: string): (boolean, any, any)
    local ok, key, why = pcall(vise.gameui.picture_load, path, name)
    if ok and type(key) == "string" then
        Held.keys[key] = true
    end
    return ok, key, why
end
function Held.release()
    local n, late = 0, 0
    for key in Held.keys do
        local ok, done = pcall(vise.gameui.picture_release, key)
        n += 1
        if not ok or not done then
            late += 1
        end
    end
    Held.keys = {}
end

local Banner = (function()
    -- level: how far the bar has come down, 0 to 1. timer: what is left of the time to steer your wreck, 1 to 0; push: where the stick points
    local M = { level = 0.0, timer = nil :: number?, push = 0.0 }
    -- kind, sound, seconds, another banner's icon
    local LIST: { [string]: any } = {
        takedown = { "down", "takedown", 2.3 }, walltakedown = { "down", "takedown", 2.3 }, wreckingball = { "down", "takedown", 2.3 }, takedown2 = { "down", "takedown", 2.3 },
        takedown3 = { "down", "takedown", 2.3, "takedown2" }, hotstreak = { "down", "takedown", 2.3 },
        slam = { "hit", "hit", 1.6 }, ram = { "hit", "hit", 1.6 }, rubbin = { "hit", "hit", 1.6 }, grindin = { "hit", "hit", 1.6 }, dueling = { "hit", "hit", 1.6 },
        crashescape = { "hit", "light", 1.6 }, air = { "light", "light", 1.6 }, nearmiss = { "light", "light", 1.6 },
        nudge = { "bad", "hurt", 1.7 }, shunt = { "bad", "hurt", 1.8 },
        wrecked = { "bad", "wrecked", 2.6 }, takendown = { "bad", "wrecked", 2.6, "wrecked" }, critical = { "bad", "hurt", 2.6 },
    }
    -- The letters: picture width, words' width, then each letter: x in the picture, width, x in the words.
    local LETTERS: { [string]: any } = {
        takedown = {992,524,{2,117,-20},{121,109,47},{232,107,106},{341,100,164},{443,104,215},{549,104,269},{655,128,324},{785,109,403},{896,92,462}},
        walltakedown = {1388,728,{2,120,-20},{124,94,49},{220,87,91},{309,87,128},{398,117,184},{517,109,252},{628,107,311},{737,100,369},{839,104,419},{945,104,474},{1051,128,528},{1181,109,607},{1292,92,666}},
        wreckingball = {1284,617,{2,120,-20},{124,91,49},{217,87,88},{306,90,125},{398,93,164},{493,72,205},{567,93,227},{662,90,269},{754,116,328},{872,109,394},{983,100,453},{1085,100,504},{1187,92,555}},
        takedown2 = {1560,872,{2,99,-20},{103,94,28},{199,93,71},{294,87,113},{383,90,149},{475,90,188},{567,108,228},{677,93,284},{772,112,347},{886,85,436},{973,109,471},{1084,120,556},{1206,116,652},{1324,104,718},{1430,128,773}},
        takedown3 = {1560,871,{2,99,-20},{103,94,28},{199,93,71},{294,87,113},{383,90,149},{475,90,188},{567,108,228},{677,93,284},{772,112,347},{886,85,435},{973,109,470},{1084,120,555},{1206,116,651},{1324,104,718},{1430,128,772}},
        hotstreak = {1756,914,{2,99,-20},{103,94,28},{199,93,71},{294,87,113},{383,90,149},{475,90,188},{567,108,228},{677,93,284},{772,116,347},{890,104,414},{996,106,468},{1104,113,550},{1219,106,614},{1327,105,670},{1434,100,725},{1536,109,776},{1647,107,836}},
        slam = {540,278,{2,113,-20},{117,100,43},{219,109,94},{330,112,153},{444,92,216}},
        ram = {440,231,{2,116,-20},{120,109,47},{231,112,106},{345,92,169}},
        rubbin = {716,351,{2,116,-20},{120,104,47},{226,104,101},{332,104,155},{438,79,210},{519,109,240},{630,81,299}},
        grindin = {1272,607,{2,98,-20},{102,91,27},{195,87,67},{284,94,104},{380,91,142},{473,115,203},{590,105,268},{697,79,323},{778,109,353},{889,104,412},{995,79,467},{1076,109,496},{1187,81,555}},
        dueling = {824,407,{2,116,-20},{120,104,46},{226,100,101},{328,100,151},{430,79,202},{511,109,232},{622,103,291},{727,92,345}},
        crashescape = {1212,597,{2,98,-20},{102,91,27},{195,94,67},{291,89,107},{382,90,145},{474,111,204},{587,102,266},{691,103,318},{796,109,371},{907,104,430},{1013,100,484},{1115,92,535}},
        air = {312,155,{2,120,-20},{124,79,50},{205,105,80}},
        nearmiss = {804,402,{2,103,-20},{107,87,32},{196,94,69},{292,91,112},{385,126,171},{513,79,248},{594,102,277},{698,102,330}},
        nudge = {640,327,{2,121,-20},{125,104,52},{231,104,106},{337,103,161},{442,100,215},{544,92,265}},
        shunt = {1296,633,{2,95,-20},{99,92,24},{193,91,65},{286,91,105},{379,87,145},{468,96,181},{566,87,227},{655,113,283},{770,104,346},{876,104,401},{982,109,455},{1093,106,515},{1201,92,571}},
        wrecked = {876,460,{2,145,-20},{149,105,75},{256,100,131},{358,103,181},{463,107,235},{572,100,293},{674,104,343},{780,92,398}},
        takendown = {1040,532,{2,99,-20},{103,94,28},{199,93,71},{294,87,113},{383,93,149},{478,116,212},{596,104,278},{702,128,333},{832,109,411},{943,92,470}},
        critical = {1468,699,{2,98,-20},{102,91,27},{195,72,67},{269,91,88},{362,72,128},{436,90,150},{528,94,187},{624,87,230},{713,116,287},{831,109,353},{942,112,412},{1056,109,475},{1167,103,532},{1272,100,586},{1374,92,637}},
    }
    -- Where each picture is: sheet, x, y, width, height. All on a few sheets, because the game
    -- has room for only about 64 pictures of all mods together.
    local HEIGHTS = { 2048, 2048, 1540 }
    local PARTS: { [string]: { number } } = {
        arrow = { 1, 1874, 1860, 160, 160 },
        bar = { 3, 0, 1528, 8, 8 },
        icon_air = { 3, 0, 372, 256, 256 },
        icon_crashescape = { 3, 260, 372, 256, 256 },
        icon_critical = { 3, 520, 372, 256, 256 },
        icon_dueling = { 3, 780, 372, 256, 256 },
        icon_grindin = { 3, 1040, 372, 256, 256 },
        icon_hotstreak = { 3, 1300, 372, 256, 256 },
        icon_nearmiss = { 3, 1560, 372, 256, 256 },
        icon_nudge = { 3, 0, 632, 256, 256 },
        icon_ram = { 3, 260, 632, 256, 256 },
        icon_rubbin = { 3, 520, 632, 256, 256 },
        icon_shunt = { 3, 780, 632, 256, 256 },
        icon_slam = { 3, 1040, 632, 256, 256 },
        icon_takedown = { 3, 1300, 632, 256, 256 },
        icon_takedown2 = { 3, 1560, 632, 256, 256 },
        icon_walltakedown = { 3, 0, 892, 256, 256 },
        icon_wrecked = { 3, 260, 892, 256, 256 },
        icon_wreckingball = { 3, 520, 892, 256, 256 },
        spin_air = { 3, 1820, 372, 195, 184 },
        spin_crashescape = { 3, 652, 1152, 637, 184 },
        spin_dueling = { 3, 1293, 1152, 447, 184 },
        spin_grindin = { 3, 0, 1152, 648, 184 },
        spin_hotstreak = { 1, 0, 1860, 954, 184 },
        spin_nearmiss = { 3, 0, 1340, 443, 184 },
        spin_ram = { 3, 1744, 1152, 272, 184 },
        spin_rubbin = { 3, 447, 1340, 391, 184 },
        spin_slam = { 2, 1688, 1860, 319, 184 },
        spin_takedown = { 3, 1441, 892, 564, 184 },
        spin_takedown2 = { 1, 958, 1860, 912, 184 },
        spin_takedown3 = { 2, 0, 1860, 911, 184 },
        spin_walltakedown = { 2, 915, 1860, 769, 184 },
        spin_wreckingball = { 3, 780, 892, 657, 184 },
        word_air = { 1, 1564, 744, 312, 368 },
        word_crashescape = { 2, 0, 1116, 1212, 368 },
        word_critical = { 1, 0, 1116, 1468, 368 },
        word_dueling = { 2, 1216, 1116, 824, 368 },
        word_grindin = { 2, 0, 744, 1272, 368 },
        word_hotstreak = { 1, 0, 0, 1756, 368 },
        word_nearmiss = { 3, 880, 0, 804, 368 },
        word_nudge = { 1, 1392, 1488, 640, 368 },
        word_ram = { 1, 1564, 372, 440, 368 },
        word_rubbin = { 2, 1300, 0, 716, 368 },
        word_shunt = { 2, 0, 0, 1296, 368 },
        word_slam = { 1, 1472, 1116, 540, 368 },
        word_takedown = { 2, 1044, 1488, 992, 368 },
        word_takedown2 = { 1, 0, 372, 1560, 368 },
        word_takedown3 = { 1, 0, 744, 1560, 368 },
        word_takendown = { 2, 0, 1488, 1040, 368 },
        word_walltakedown = { 1, 0, 1488, 1388, 368 },
        word_wrecked = { 3, 0, 0, 876, 368 },
        word_wreckingball = { 2, 0, 372, 1284, 368 },
    }
    local ICON, CELL, TOP = 112, 184, 300 -- on a screen 1080 high; the letters are drawn at half size
    local pics: { [string]: any } = {}
    local todo: { number }? = nil
    local now, big, began = nil :: any, false, 0.0
    -- Asks for the sheets of the next race. One is read each frame, while the screen is still black.
    function M.ready()
        if TUNE.banners <= 0 or todo ~= nil then
            return
        end
        todo = {}
        for n = #HEIGHTS, 1, -1 do
            table.insert(todo :: any, n)
        end
    end
    function M.load_step()
        local n = if todo ~= nil then table.remove(todo) else nil
        if n == nil then
            return
        end
        local ok, key, why = Held.load("road_rage/banners/sheet" .. n .. ".png", "rr_sheet" .. n)
        if ok and type(key) == "string" then
            for name, p in PARTS do
                if p[1] == n then
                    pics[name] = { key = key, hash = vise.joaat("rr_sheet" .. n), u = p[2] / 2048, v = p[3] / HEIGHTS[n], w = p[4] / 2048, h = p[5] / HEIGHTS[n] }
                end
            end
        else
            log("banner sheet " .. n .. " not loaded: " .. tostring(if ok then why else key))
        end
    end
    function M.stop()
        now = nil
        M.timer = nil
    end
    function M.in_bar(): boolean
        return now ~= nil and now.bar
    end
    local silent: { [string]: boolean } = {} -- files that aren't there: asked for once
    local function play(file: string)
        if TUNE.sound <= 0 or silent[file] then
            return
        end
        local ok, id, why = pcall(vise.audio.play_at, "road_rage/sounds/" .. file .. ".wav", 0, 0, 0, { volume = TUNE.sound_v })
        if not ok or id == nil or id == false then
            silent[file] = true
            log("no sound " .. file .. ": " .. tostring(if ok then why else id))
        end
    end
    -- Whether it is shown. first: replaces any other; the rest wait their turn or are left out. step: how high a takedown sounds, 1 to 4.
    function M.show(name: string, first: boolean, step: number?, secs: number?): boolean
        local b = LIST[name]
        if TUNE.banners <= 0 or b == nil or pics["word_" .. name] == nil or pics["icon_" .. (b[4] or name)] == nil then
            return false
        end
        if not first and now ~= nil and (big or clock - began < 1.2) then
            return true
        end
        now, big, began = { word = pics["word_" .. name], spin = pics["spin_" .. name], icon = pics["icon_" .. (b[4] or name)], letters = LETTERS[name], kind = b[1], secs = secs or b[3],
            bar = TUNE.bars > 0 and (b[1] == "down" or b[2] == "wrecked") }, first, clock
        if now.bar then
            began += 0.12 -- the bar first
        end
        play(if b[2] == "takedown" then "takedown" .. math.clamp(step or 1, 1, 4) else b[2])
        return true
    end
    -- Every frame. Drawn like the game's own pictures, under its menus.
    function M.step()
        local vw, vh = vise.ui.viewport_size()
        local wide = 1080 * vw / vh
        if M.level > 0 and TUNE.bars > 0 and pics.bar ~= nil then
            local tall = TUNE.bars * M.level * M.level * (3 - 2 * M.level)
            local lines = { { TUNE.bars, tall - TUNE.bars / 2, 0, 0, 0, 1 }, { 0.003, tall + 0.0015, 255, 61, 151, 1 } } -- the bar, a thin pink edge
            local left = M.timer
            if left ~= nil then -- the edge runs out from right to left
                lines[2] = { 0.006, tall + 0.003, 74, 22, 48, 1 }
                lines[3] = { 0.006, tall + 0.003, 255, 61, 151, math.max(left, 0.001) }
            end
            for _, line in lines do
                try("GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV", "u64,u32,f32,f32,f32,f32,f32,i32,i32,i32,i32,f32,f32,f32,f32->",
                    pics.bar.key, pics.bar.hash, line[6] / 2, line[2], line[6], line[1], 0.0, line[3], line[4], line[5], 255, pics.bar.u + pics.bar.w * 0.4, pics.bar.v + pics.bar.h * 0.4, pics.bar.u + pics.bar.w * 0.6, pics.bar.v + pics.bar.h * 0.6)
            end
            -- Top right: where the stick can push your wreck. White and beckoning, pink while you push that way.
            local a = pics.arrow
            if left ~= nil and a ~= nil then
                for side = -1, 1, 2 do
                    local held = M.push * side > 0.15
                    local px = if held then 74 else 60
                    local x = wide - 100 - (if side < 0 then 88 else 0) + side * (if held then 7 else 4 * math.max(math.sin(clock * 7), 0))
                    try("GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV", "u64,u32,f32,f32,f32,f32,f32,i32,i32,i32,i32,f32,f32,f32,f32->",
                        a.key, a.hash, x / wide, tall - TUNE.bars / 2, px / wide, px / 1080, 0.0, 255, if held then 61 else 255, if held then 151 else 255, 255,
                        if side > 0 then a.u else a.u + a.w, a.v, if side > 0 then a.u + a.w else a.u, a.v + a.h)
                end
            end
        end
        local b = now
        if b == nil then
            return
        end
        local t = clock - began
        if t < 0 then
            return
        end
        if t >= b.secs then
            now = nil
            return
        end
        local size = TUNE.banner_size
        local mid_x, mid_y = wide / 2, TOP
        local out = math.clamp((t - b.secs + 0.2) / 0.2, 0, 1) -- the end: wide and flat
        local sx, sy = size * (1 + 0.9 * out * out), size * (1 - out * out)
        -- x, y: from the middle of the banner; u1 to v2: the part of the picture
        local function draw(pic: any, x: number, y: number, w: number, h: number, turn: number, alpha: number, u1: number?, v1: number?, u2: number?, v2: number?)
            if alpha <= 0.01 or now == nil then
                return
            end
            local ok, why = try("GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV", "u64,u32,f32,f32,f32,f32,f32,i32,i32,i32,i32,f32,f32,f32,f32->",
                pic.key, pic.hash, (mid_x + x * sx) / wide, (mid_y + y * sy) / 1080, w * sx / wide, h * sy / 1080, -turn, -- the game turns to the left, everything here to the right
                255, 255, 255, math.floor(math.min(alpha, 1) * 255), pic.u + (u1 or 0) * pic.w, pic.v + (v1 or 0) * pic.h, pic.u + (u2 or 1) * pic.w, pic.v + (v2 or 1) * pic.h)
            if not ok then
                log("banner not drawn: " .. tostring(why))
                now, TUNE.banners = nil, 0
            end
        end
        -- The game turns pictures as if the screen were square, which slants them. In thin strips, each with its angle put right, it doesn't show.
        local function turned(pic: any, x: number, y: number, w: number, h: number, turn: number, alpha: number)
            local cos, sin, shape = math.cos(turn), math.sin(turn), vw / vh
            local long = math.sqrt(cos * cos + shape * shape * sin * sin)
            local a = math.atan2(shape * sin, cos)
            local thick = h / 14 / (cos * math.cos(a) + sin * shape * math.sin(a))
            for k = 1, 14 do
                local d = ((k - 0.5) / 14 - 0.5) * h
                draw(pic, x - sin * d, y + cos * d, w * long, thick * 1.06, a, alpha, 0.0, (k - 1) / 14, 1.0, k / 14)
            end
        end
        local words = b.letters
        local count, wide_w = #words - 2, words[2] * 0.5
        -- Where the icon (its middle) and the words (their left end) stand.
        local ix, wx, wy = 0.0, 0.0, 0.0
        if b.kind == "bad" then
            wx = -(wide_w + ICON - 10) / 2
            ix = wx + wide_w - 10 + ICON / 2
        elseif b.kind == "light" then
            local start = if wide_w < ICON then (ICON - wide_w) / 2 else 26
            ix, wy = -(math.max(start + wide_w, ICON) - ICON) / 2, 32
            wx = ix - ICON / 2 + start
        else
            local over = if b.kind == "down" then 5 else 10
            ix = -(wide_w - over) / 2
            wx = ix + ICON / 2 - over
        end
        local mid = wx + wide_w / 2
        if b.bar then -- in the corner, on the bar
            mid_x, mid_y = 64 + (wide_w + ICON) / 2 * size, TUNE.bars * 540
        end
        -- First all borders, then all white: no letter cuts into its neighbour. place: x, y, size, turn and alpha of letter i.
        local function letters(place: (number, number) -> (number, number, number, number, number))
            for row = 0, 1 do
                for i = 1, count do
                    local l = words[i + 2]
                    local x, y, grow, turn, alpha = place(i, wx + (l[3] + l[2] / 2) * 0.5)
                    draw(b.word, x, y, l[2] * 0.5 * grow, CELL * 0.5 * grow, turn, alpha, l[1] / words[1], row / 2, (l[1] + l[2]) / words[1], (row + 1) / 2)
                end
            end
        end
        -- After landing the letters wobble for a moment, each a little later than the one before.
        local function jiggle(i: number, since: number): (number, number, number)
            if since <= 0 or since > 0.8 then
                return 0, 1, 0
            end
            local fade, swing = math.exp(-5.5 * since), since * 27 - i * 0.55
            return -9 * fade * math.sin(swing), 1 + 0.10 * fade * math.cos(swing), 0.10 * fade * math.sin(swing + 1)
        end

        if b.kind == "bad" then
            local q = math.clamp((t - 0.06) / 0.30, 0, 1) -- the icon: from nothing, too big, right
            local grow = if q < 0.6 then q / 0.6 * 1.35 else 1.35 - 0.35 * (q - 0.6) / 0.4
            draw(b.icon, ix, 0, ICON * grow, ICON * grow, 0, math.min(q * 2, 1))
            local gap = math.min(0.045, 0.42 / count)
            local function fly(late: number, light: number): any
                return function(i: number, x: number)
                    local s = t - late - (i - 1) * gap
                    local p = math.clamp(s / 0.30, 0, 1)
                    local rest = (1 - p) * (1 - p)
                    local jy, jg, jt = jiggle(0, s - 0.30) -- turned only a little: see turned()
                    return x - 34 * rest, -58 * rest * math.cos(p * 7) + jy, (1 + 0.95 * rest) * jg, -0.45 * rest * math.cos(p * 6) + jt,
                        if s <= 0 or (light < 1 and p >= 1) then 0 else math.min(p * 5, 1) * light
                end
            end
            if t < 1.0 then
                letters(fly(0.08, 0.28)) -- a pale trail
            end
            letters(fly(0, 1))
        else
            local land = 0.38
            if b.kind == "light" then
                local q = math.clamp(t / 0.36, 0, 1)
                local rest = (1 - q) * (1 - q)
                draw(b.icon, ix, 0, ICON * (1 + 0.5 * rest) * math.max(math.abs(math.cos(rest * math.pi * 1.5)), 0.06), ICON * (1 + 0.5 * rest), 0, math.min(q * 2, 1))
            else
                -- Two icons from both sides, each with a trail.
                for k = 5, 0, -1 do
                    local q = math.clamp((t - k * 0.035) / 0.32, 0, 1)
                    local far = (1 - q) * (1 - q)
                    local alpha = if k == 0 then math.min(q * 3, 1) elseif q > 0 and q < 1 then 0.32 - k * 0.05 else 0
                    if k > 0 or q < 1 then
                        draw(b.icon, ix - 420 * far, 0, ICON, ICON, 0, alpha)
                        draw(b.icon, ix + 760 * far, 0, ICON, ICON, 0, alpha)
                    end
                end
                if t >= 0.32 then
                    draw(b.icon, ix, 0, ICON, ICON, 0, 1)
                    local f = (t - 0.32) / 0.36
                    if f < 1 then
                        local wave = 1 - (1 - f) * (1 - f)
                        draw(b.icon, ix, 0, ICON * (1 + 1.5 * wave), ICON * (1 + 1.5 * wave), 0, 0.6 * (1 - f))
                    end
                end
            end
            -- The words spin in as one piece, land and jiggle.
            local q = math.clamp((t - 0.10) / (land - 0.10), 0, 1)
            if q > 0 and q < 1 and b.spin ~= nil then
                local rest = (1 - q) * (1 - q)
                turned(b.spin, mid + 130 * rest, wy - 70 * rest, (words[2] + 40) * 0.5 * (1 + 0.25 * rest), CELL * 0.5 * (1 + 0.25 * rest), -2.6 * rest, math.min(q * 2.5, 1))
            elseif q > 0 then
                local rest = (1 - q) * (1 - q)
                local turn, grow = -2.6 * rest, 1 + 0.25 * rest
                local c, s = math.cos(turn) * grow, math.sin(turn) * grow
                letters(function(i: number, x: number)
                    local jy, jg, jt = jiggle(i, t - land)
                    return mid + 130 * rest + (x - mid) * c, wy - 70 * rest + (x - mid) * s + jy, grow * jg, turn + jt, math.min(q * 2.5, 1)
                end)
            end
        end
    end
    return M
end)()

local function title(text: string, below: string, seconds: number)
    Banner.stop()
    show_now("big", text, below, seconds)
end

-- The game's own race display. Bottom right: takedowns / next medal, and the race time. At the top: the progress.
local Board = (function()
    local M = { ms = 0.0, from = 0.0, done = 0, phone = false }
    local mine, sent_at, shown = false, -100.0, false
    local label: number?, told = nil, ""
    local news, news_till = "", 0.0
    -- Something else in the progress box for a moment. False when there is no box.
    function M.say(text: string, seconds: number): boolean
        news, news_till = text, clock + seconds
        return mine and label ~= nil
    end
    local function set(name: string, sig: string, v: any)
        soft("HUD::_SET_MISSION_HUD_" .. name, sig, v)
    end
    function M.open()
        M.ms, sent_at, shown, told, news_till = 0, -100, false, "", 0
        local ok, got = try("HUD::_ACQUIRE_MISSION_HUD", "->b")
        mine = ok and got == true
    end
    function M.step(dt: number, down: number, goal_n: number)
        if not mine then
            return
        end
        M.ms += dt * 1000
        M.done = math.clamp(math.floor((here.s - M.from) / math.max(TRACK_M - M.from, 1) * 100), 0, 100)
        local fine, out = pcall(vise.gameui.phone.is_open)
        M.phone = fine and out == true
        local text = if clock < news_till then news else "PROGRESS " .. M.done .. "%"
        if TUNE.progress == 1 and text ~= told then
            -- The box takes the key of a text; each text gets its own, the one before is given back.
            told = text
            local ok, key, why = pcall(vise.gameui.text_key, text)
            if ok and type(key) == "number" then
                set("ITEM_TITLE_LABEL_HASH", "u32->", key)
                if label == nil then
                    set("ITEM_VARIANT", "i32->", 1) -- white on dark
                    set("ITEM_VISIBLE", "b->", true)
                else
                    pcall(vise.gameui.text_key_release, label)
                end
                label = key
            else
                TUNE.progress = 0
                log("no progress box: " .. tostring(if ok then why else key))
            end
        end
        if not shown then
            shown = true
            set("PRIMARY_COUNTDOWN_VISIBLE", "b->", shown)
            set("SHOW_TIMER", "b->", shown)
        end
        if clock - sent_at < 0.06 then
            return
        end
        set("TIMER_DURATION", "i32->", math.floor(M.ms))
        set("PAGE_INDEX", "i32->", down)
        set("PHASE", "i32->", goal_n)
        sent_at = clock
    end
    function M.close()
        if mine then
            mine = false
            if label ~= nil then
                set("ITEM_VISIBLE", "b->", false)
                set("ITEM_VARIANT", "i32->", 0)
                pcall(vise.gameui.text_key_release, label)
                label = nil
            end
            set("SHOW_TIMER", "b->", false)
            set("PRIMARY_COUNTDOWN_VISIBLE", "b->", false)
            soft("HUD::_UI_DESTROY_MISSION_HUD", "->")
        end
    end
    return M
end)()

-- What a race asks for: more takedowns for a longer way.
-- Your lives in this race. Every wreck of your own costs one.
local Lives = { left = 0, all = 0, warn = false, over = false, stage = 0, dead_at = nil :: number?,
    promised = nil :: number? } -- the distance the phone app worked its numbers out for
function Lives.count(metres: number): number
    return math.clamp(math.floor(metres / 1000 * TUNE.lives_km + 0.5), TUNE.lives_min, TUNE.lives_max)
end
function Lives.blow() end
function Lives.set(metres: number)
    Lives.all = Lives.count(metres)
    Lives.left, Lives.warn, Lives.over = Lives.all, false, false
    Lives.stage, Lives.dead_at = 0, nil
end
local Marks: any = nil

local Goals = (function()
    local M = { list = { 1, 2, 3 } }
    local NAMES = { "bronze", "silver", "gold" }
    function M.count_for(metres: number): { number }
        local km, last, list = metres / 1000, 0, {}
        for i, per_km in { TUNE.bronze, TUNE.silver, TUNE.gold } do
            last = math.max(math.floor(km * per_km + 0.5), last + 1)
            list[i] = last
        end
        return list
    end
    function M.set(metres: number)
        M.list = M.count_for(metres)
    end
    function M.next(): number
        for _, n in M.list do
            if takedowns < n then
                return n
            end
        end
        return M.list[3]
    end
    function M.count(): string
        for i, n in M.list do
            if takedowns < n then
                return string.format("%d of %d for %s", takedowns, n, NAMES[i])
            elseif takedowns == n then
                return (NAMES[i]:gsub("^%l", string.upper)) .. " reached"
            end
        end
        return takedowns .. " in all"
    end
    function M.level(): number
        for i = 3, 1, -1 do
            if takedowns >= M.list[i] then
                return i
            end
        end
        return 0
    end
    function M.medal(): string
        for i = 3, 1, -1 do
            if takedowns >= M.list[i] then
                return NAMES[i]
            end
        end
        return "No medal"
    end
    function M.result(): string
        for i = 3, 1, -1 do
            if takedowns >= M.list[i] then
                return string.format("%s: %d takedown%s", (NAMES[i]:gsub("^%l", string.upper)), takedowns, if takedowns == 1 then "" else "s")
            end
        end
        return string.format("%d of %d takedowns for bronze", takedowns, M.list[1])
    end
    return M
end)()

-- What you achieved, kept between sessions. A route is known again by where it starts and ends.
local Results = (function()
    local M = { now = nil :: any, counts = false }
    local all: any = nil
    local function load(): any
        if all == nil then
            local ok, was = pcall(vise.storage.get, "results")
            all = if ok and type(was) == "table" then was else {}
            for _, k in { "races", "gold", "silver", "bronze", "most" } do
                all[k] = if type(all[k]) == "number" then all[k] else 0
            end
            all.routes = if type(all.routes) == "table" then all.routes else {}
        end
        return all
    end
    function M.totals(): any
        return load()
    end
    function M.find(route: any): (any, number?)
        for i, r in load().routes do
            if r.sx ~= nil and (r.sx - route.sx) ^ 2 + (r.sy - route.sy) ^ 2 < 300 ^ 2 and (r.gx - route.gx) ^ 2 + (r.gy - route.gy) ^ 2 < 150 ^ 2 then
                return r, i
            end
        end
        return nil, nil
    end
    -- After the finish. True when it beats an earlier result on this route: medal first, then takedowns, then time.
    function M.save(medal: number, downs: number, secs: number): boolean
        local route = M.now
        if route == nil or not M.counts then
            return false
        end
        M.counts = false
        local a = load()
        a.races += 1
        a.most = math.max(a.most, downs)
        if medal > 0 then
            local name = ({ "bronze", "silver", "gold" })[medal]
            a[name] += 1
        end
        local old, i = M.find(route)
        local better = old == nil or medal > old.medal or (medal == old.medal and (downs > old.downs or (downs == old.downs and secs < old.secs)))
        if better then
            if i ~= nil then
                table.remove(a.routes, i)
            end
            route.medal, route.downs, route.secs = medal, downs, secs
            table.insert(a.routes, route)
            if #a.routes > 100 then
                table.remove(a.routes, 1)
            end
        end
        local ok, done = pcall(vise.storage.set, "results", a)
        if not ok or done == false then
            log("result not saved: " .. tostring(done))
        end
        return better and old ~= nil
    end
    return M
end)()

-- The names for what you do.
local Calls = (function()
    local M = {}
    local said_at = -100.0
    local air_t = 0.0
    local NAMES: { [string]: string } = { Slam = "slam", Ram = "ram", Nudge = "nudge", Shunt = "shunt", Grind = "grindin", ["Rubbin'"] = "rubbin", Air = "air",
        ["Near miss"] = "nearmiss", ["Crash escape"] = "crashescape", Dueling = "dueling" }
    function M.say(text: string)
        local name = NAMES[string.match(text, "^(.-)  ") or text]
        if name ~= nil and (Banner.show(name, false)) then
            return
        end
        if TUNE.callouts == 1 and clock - said_at > 0.9 then
            said_at = clock
            pcall(function()
                GameUI.notice("toast", "", text, { seconds = 2 })
            end)
        end
    end
    function M.reset()
        air_t = 0
    end
    -- Close past another car, much faster than it and without a touch. from, to: metres ahead of you, before and now.
    local near: { [any]: { gap: number, quiet: number } } = {}
    function M.pass(car: string, gap: number, across: number, faster: number, touching: boolean, crashed: boolean)
        local n = near[car]
        if n == nil then
            n = { gap = gap, quiet = -100 }
            near[car] = n
        end
        if touching then
            n.quiet = clock
        end
        if n.gap > 0 and gap <= 0 and n.gap - gap < 12 and math.abs(across) < 3.4 and faster > (if crashed then 18 else 11) and clock - n.quiet > 1.5 then
            n.quiet = clock + 3
            M.say(if crashed then "Crash escape" else "Near miss")
        end
        n.gap = gap
    end
    -- Hits going both ways with the same car within a few seconds.
    local duel = { car = nil :: any, mine = -100.0, its = -100.0 }
    function M.hit(car: string, mine: boolean): boolean
        if duel.car ~= car then
            duel.car, duel.mine, duel.its = car, -100, -100
        end
        if mine then
            duel.mine = clock
        else
            duel.its = clock
        end
        if math.abs(duel.mine - duel.its) < 4 then
            duel.car = nil
            M.say("Dueling")
            return true
        end
        return false
    end
    -- calm: not just put back, hit or wrecked
    function M.step(dt: number, car: string, calm: boolean)
        if not calm then
            M.reset()
            return
        end
        local _, up = try("ENTITY::IS_ENTITY_IN_AIR", "h->b", car)
        if up == true then
            air_t += dt
        else
            if air_t > 0.6 then
                M.say(string.format("Air  %.1f s", air_t))
            end
            air_t = 0
        end
    end
    function M.sparks(_car: string, _speed: number) end -- filled in below
    return M
end)()

local Combo = { n = 0, at = -100.0 }
local down_at: number? = nil -- since when you are wrecked

-- The whole picture on a takedown and on your own wreck, with the game's own picture values: a kick of colour fringes at the edges, then a tint
-- that stays as long as the shot does. A takedown is pink and rich, your own wreck pale, and red when a rival did it. No flashing.
local Effects = (function()
    local M = {}
    -- kick: colour fringes; colour: 1 = the game's, 0 = grey; g, b: how much green and blue is left at the kick, and after it
    local LOOKS = {
        takedown = { kick = 0.45, colour = 1.45, g = 0.55, b = 0.85, g2 = 0.92, b2 = 0.98 },
        wreckingball = { kick = 0.6, colour = 1.6, g = 0.45, b = 0.8, g2 = 0.88, b2 = 0.97 },
        wrecked = { kick = 0.7, colour = 0.2, g = 1.0, b = 1.0, g2 = 1.0, b2 = 1.0 },
        takendown = { kick = 0.7, colour = 0.35, g = 0.35, b = 0.4, g2 = 0.72, b2 = 0.74 },
    }
    local held: { [string]: boolean } = {}
    local look: any = nil
    local began, level, more = 0.0, 0.0, 1.0
    local function hold(name: string, value: number, neutral: number)
        if math.abs(value - neutral) > 0.004 then
            local ok, set = try("VISE::_SET_TIMECYCLE_VAR_OVERRIDE", "u32,f32->b", vise.joaat(name), value)
            if ok and set == true then
                held[name] = true
            end
        elseif held[name] then
            held[name] = nil
            try("VISE::_CLEAR_TIMECYCLE_VAR_OVERRIDE", "u32->b", vise.joaat(name))
        end
    end
    -- n: which takedown in a row
    function M.start(name: string, n: number)
        if TUNE.effects > 0 then
            look, began, level = LOOKS[name], clock, 1.0
            more = TUNE.effects * (1 + 0.12 * math.min(n - 1, 3))
        end
    end
    function M.step(dt: number, lasting: boolean)
        if look == nil then
            return
        end
        local t = clock - began
        if t > 0.5 and not lasting then
            level = math.max(level - dt / 0.35, 0)
        end
        local kick = math.exp(-4.5 * t)
        local stay = level * math.min(t / 0.12, 1) * more
        local function tint(first: number, after: number): number
            return math.max(1 + ((after - 1) + (first - after) * kick) * stay, 0)
        end
        hold("chrom_aberration_coeff", look.kick * kick * level * more, 0)
        hold("postfx_desaturation", math.max(1 + (look.colour - 1) * stay, 0), 1)
        hold("postfx_correct_col_g", tint(look.g, look.g2), 1)
        hold("postfx_correct_col_b", tint(look.b, look.b2), 1)
        if level <= 0 then
            look = nil
        end
    end
    function M.stop()
        look = nil
        for name in held do
            try("VISE::_CLEAR_TIMECYCLE_VAR_OVERRIDE", "u32->b", vise.joaat(name))
        end
        held = {}
    end
    return M
end)()

local After = { on = false, n = 0, from = -100.0, used = 0.0, more = 0.0, v = 0.0, near = {} :: { [string]: boolean }, hit = function() end } -- Wrecking Ball, see further down
-- On your screen and near enough to notice: nothing may vanish there.
local Sight = { x = buffer.create(4), y = buffer.create(4) }
function Sight.sees(car: string, far: number): boolean
    local x, y, z = pos(car)
    local cx, cy = N("CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
    if (x - cx) ^ 2 + (y - cy) ^ 2 > far * far or Racer.black() then
        return false
    end
    local ok, seen = try("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b", x, y, z + 0.5, Sight.x, Sight.y)
    return ok and seen == true
end

local function wreck(r: Rival, credit: boolean, why: string)
    local quiet, alone = false, why == "by itself"
    if credit and down_at ~= nil then
        if After.on and After.used > 0.15 and After.near[r.car] ~= true then
            why = "wreckingball"
            credit = After.n < TUNE.after_most -- more than that don't count: a medal for losing a life would be too cheap
            After.n += 1
        else -- the one that took you down, or a crash you had no hand in. Your own hit from just before still counts, but "Taken down" stays
            credit = r.hurt_at <= After.from and After.from - r.hurt_at < TUNE.credit_s
            quiet = true
        end
    end
    local at = table.find(rivals, r)
    if at ~= nil then
        table.remove(rivals, at)
    end
    table.insert(wrecks, r)
    r.dead_at, r.credit = clock, credit
    if alone then -- no push and no show: it stays as it is and where it is
        soft("VEHICLE::SET_VEHICLE_OUT_OF_CONTROL", "h,b,b,h->", r.car, false, false, r.ped)
        spawn_after = clock + 1.0
        crashes += 1
        r.fate, r.boom_at = "lies there", clock + 0.3
        return
    end
    Broken.show(r.car, 3, 0)
    -- What the game does when a driver is shot. Not its "blow up on the next touch": that stays on the car when it is used again.
    soft("VEHICLE::SET_VEHICLE_OUT_OF_CONTROL", "h,b,b,h->", r.car, false, false, me())
    -- Thrown aside, away from you, and rolling.
    local x, y = pos(r.car)
    local px, py = pos(you :: string)
    local vx, vy, vz = vel(r.car)
    local h = heading(r.car)
    local rx, ry = math.cos(h), math.sin(h)
    local s = if (x - px) * rx + (y - py) * ry >= 0 then 1 else -1
    try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", r.car, vx + rx * s * 5, vy + ry * s * 5, vz + 3.0)
    soft("ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->", r.car, -math.sin(h) * s * 3.5, math.cos(h) * s * 3.5, -s * 1.5)
    spawn_after = clock + 1.0
    if credit then
        takedowns += 1
        if why == "wreckingball" then
            After.hit()
        end
        cam_side = -s
        r.v_slow = if vx * vx + vy * vy > 9 then math.atan2(-vx, vy) else h
        if down_at == nil then -- with your own wreck the camera stays where it is
            takedown_view(r)
        end
        local how = if why == "grind" then "Grind" elseif why == "crashed" then "Into the wall" elseif why == "head-on" then "Head-on" elseif why == "wreckingball" then "Wrecking Ball" else r.how
        Combo.n = if clock - Combo.at < TUNE.combo_s then Combo.n + 1 else 1
        Combo.at = clock
        local lot = math.random()
        r.fate = if Combo.n > 3 or lot < TUNE.explode then "explodes" elseif lot < TUNE.explode + TUNE.burn then "burns" else "lies there"
        local walled = why == "grind" or why == "crashed" or why == "head-on"
        local banner = if why == "wreckingball" then "wreckingball" elseif Combo.n > 3 then "hotstreak" elseif Combo.n > 1 then "takedown" .. Combo.n elseif walled then "walltakedown" else "takedown"
        local moving = quiet or Banner.show(banner, true, Combo.n, if View.on then math.max((slow_until or clock) - clock, 1.8) else nil)
        if not quiet then
            Effects.start(if why == "wreckingball" then why else "takedown", Combo.n)
        end
        if moving then
            if shown ~= nil then
                pcall(vise.gameui.cancel, shown)
                shown = nil
            end
        elseif Combo.n > 3 then
            title("Hot streak", if how ~= "" then string.format("%dx - %s", Combo.n, how) else Combo.n .. "x", 2)
        else
            title(if Combo.n > 1 and why ~= "wreckingball" then string.format("Takedown %dx", Combo.n) else "Takedown", how, 2)
        end
    else
        crashes += 1
        r.fate = if math.random() < TUNE.explode then "explodes" else "lies there"
    end
    r.boom_at = clock + 0.7 + math.random() * 0.8 -- while the camera is on it, not as it comes back to you
end

local shield_until: number? = nil -- your car can't be blown up by a wreck next to it
local function drive_wrecks()
    if shield_until ~= nil and clock > shield_until then
        shield_until = nil
        try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", you, TUNE.god == 1 and TUNE.real <= 0)
    end
    for i = #wrecks, 1, -1 do
        local r = wrecks[i]
        local age = clock - r.dead_at
        if not alive(r.car) then
            table.remove(wrecks, i)
        else
            if down_at == nil and slow_until == nil then
                local wx, wy = pos(r.car)
                local at = locate(wx, wy, here.s)
                local ox, oy = vel(r.car)
                local _, now = try("ENTITY::IS_ENTITY_TOUCHING_ENTITY", "h,h->b", you, r.car)
                Calls.pass(r.car, at.s - here.s, at.lat - here.lat, your_v - math.sqrt(ox * ox + oy * oy), now == true, true)
            end
            if r.fate == "explodes" and not r.blown and clock > (r.boom_at or 0) then -- a blast next to you would flip your car: wait until you are clear
                local yx, yy = pos(you :: string)
                local wx, wy = pos(r.car)
                if (wx - yx) ^ 2 + (wy - yy) ^ 2 < 22 * 22 then
                    r.boom_at = clock + 0.1
                    if age > 5 then
                        r.fate = "burns"
                    end
                end
            end
            if not r.blown and clock > (r.boom_at or 0) then
                r.blown = true
                local _, burnt = try("VEHICLE::IS_VEHICLE_WRECKED", "h->b", r.car)
                if r.fate ~= "explodes" then
                    soft("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", r.car, false, true, true)
                    if r.fate == "burns" and burnt ~= true then
                        soft("VEHICLE::SET_VEHICLE_ENGINE_HEALTH", "h,f32->", r.car, 0.2)
                    end
                elseif burnt ~= true then
                    shield_until = clock + 0.6
                    try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", you, true)
                    soft("VEHICLE::EXPLODE_VEHICLE", "h,b,b,h->", r.car, true, false, me())
                end
            end
            -- Out of the way once you are past it: a wreck on the road stops the pack and brings the fire engine.
            local x, y = pos(you :: string)
            local bx, by = pos(r.car)
            local w = locate(bx, by, r.s)
            r.s, r.lat = w.s, w.lat
            local far = math.sqrt((bx - x) ^ 2 + (by - y) ^ 2)
            local h = heading(you :: string)
            local behind = (bx - x) * -math.sin(h) + (by - y) * math.cos(h) < 0
            if cam_on ~= r and ((age > 3 and behind and far > 45) or age > 14) and (#crew == 0 or not Sight.sees(r.car, 300)) then -- in sight it stays, unless no car is left for a new rival
                table.remove(wrecks, i)
                let_go(r)
            end
        end
    end
end

-- Sideways room: around wrecks ahead and other rivals next to it.
local function avoid(r: Rival, want: number, at: At): number
    for _, w in wrecks do
        local ds = w.s - at.s
        if ds > 0 and ds < 25 + r.v * 0.9 and math.abs(w.lat - want) < 3.2 then
            want = if w.lat > 0 then w.lat - 3.6 else w.lat + 3.6
        end
    end
    for _, c in Traffic.list do
        local ds = c.s + c.v * (clock - c.t) - at.s
        if ds > -6 and ds < 14 + math.max(r.v - c.v, 0) * 1.7 and math.abs(c.lat - want) < 3 then
            local right = c.lat + 3.4 < at.half - 1 and (at.lat >= c.lat or c.lat - 3.4 < 1 - at.half)
            want = if right then c.lat + 3.4 else c.lat - 3.4
        end
    end
    for _, o in rivals do
        if o ~= r and math.abs(o.s - at.s) < 9 and math.abs(o.lat - want) < 2.6 then
            want = if r.lat > o.lat or (r.lat == o.lat and r.id > o.id) then o.lat + 2.8 else o.lat - 2.8
        end
    end
    return want
end

local function shove(r: Rival, at: At, metres_s: number)
    local vx, vy, vz = vel(r.car)
    try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", r.car, vx + at.dy * metres_s, vy - at.dx * metres_s, vz)
end

local your_hp, hit_you_at, touch_at = 100.0, -100.0, -100.0
local your_drop, your_drop_at = 0.0, -100.0 -- what the game itself just took, so one hit doesn't count twice
local function hurt_you(amount: number, by_rival: boolean)
    if down_at ~= nil or clock < safe_until then
        return
    end
    if clock - your_drop_at < 0.4 then
        amount = math.max(amount - your_drop, 0)
        your_drop = 0
    end
    your_hp -= amount
    if by_rival then
        hit_you_at = clock
    end
end

-- The game's own races give every opponent new, partly random catch-up values twice a second, and change its pace by about 10 % for a
-- while. The same here: a wandering distance to you, small changes of speed, and now and then a burst or a slower moment.
local function vary(r: Rival, dt: number, gap: number)
    if clock > r.pick_at then
        r.pick_at = clock + 0.4 + math.random() * 0.2
        r.wander_to = math.clamp(r.wander_to + (math.random() * 2 - 1) * 5, -7, 7)
        r.pace = (math.random() * 2 - 1) * 1.2 + (if r.mood == "burst" then 3 elseif r.mood == "slow" then -3 else 0)
    end
    if clock > r.mood_until then
        local dice = math.random()
        -- No burst while you are on its bumper: that would only take the takedown away.
        r.mood = if dice < 0.25 and (gap > 16 or gap < -8) then "burst" elseif dice > 0.72 then "slow" else "steady"
        r.mood_until = clock + (if r.mood == "steady" then 2 + math.random() * 3 else 1.5 + math.random() * 1.5)
    end
    r.wander += math.clamp(r.wander_to - r.wander, -5 * dt, 5 * dt)
end

-- Who is next in line: 1 = the nearest racer ahead, or the nearest chaser behind.
local function line_up()
    for _, role in { "race", "chase" } do
        local list = {}
        for _, r in rivals do
            if r.role == role then
                table.insert(list, r)
            end
        end
        table.sort(list, function(a, b)
            if a.s == b.s then
                return a.id < b.id
            end
            return if role == "race" then a.s < b.s else a.s > b.s
        end)
        for i, r in list do
            r.slot = i
        end
        if role == "race" and list[1] ~= nil then
            local a, b = list[1], list[2]
            if math.abs(a.lat - here.lat) > 1.5 then
                a.beside = if a.lat > here.lat then 1 else -1
            end
            if b ~= nil then
                b.beside = -a.beside
            end
        end
    end
end

local function drive_rival(r: Rival, dt: number, x: number, y: number, z: number, vx: number, vy: number, v: number, attackers: number): number
    r.t += dt
    r.task_t += dt
    local car = r.car
    local bx, by, bz = pos(car)
    local bvx, bvy = vel(car)
    local bv = math.sqrt(bvx * bvx + bvy * bvy)
    local at = locate(bx, by, r.s)
    r.s, r.lat, r.v = at.s, at.lat, bv
    if dead(car) then -- burnt out by a fire or an explosion near it: never drive that on
        if clock - r.hurt_at < TUNE.credit_s then
            wreck(r, true, "burnt out")
        else
            wreck(r, false, "by itself")
        end
        return attackers
    end
    do
        local drop = game_took(car) / TUNE.tough
        if drop > 0 then
            r.dropped = if clock - r.dropped_at < 0.4 then r.dropped + drop else drop
            r.dropped_at = clock
            r.hp -= drop
            if clock - r.hurt_at > TUNE.credit_s and clock - touch_at > 0.5 then
                r.hp = math.max(r.hp, TUNE.out + 5) -- not your doing: that never finishes it
            end
        end
    end
    local gap = at.s - here.s -- metres ahead of you
    local across = at.lat - here.lat -- metres to your right
    local d = math.sqrt((bx - x) ^ 2 + (by - y) ^ 2)

    -- Hits: how hard, and whose doing. Remembered a moment, because the contact itself takes the speed away.
    local rel = math.sqrt((bvx - vx) ^ 2 + (bvy - vy) ^ 2)
    local yours, its
    if math.abs(gap) > 3.4 then
        local diff = (v - bv) * (if gap > 0 then 1 else -1) -- closing speed; from behind you it is the rival's doing
        yours, its = if gap > 0 then diff else 0, if gap > 0 then 0 else diff
    else
        local to = if across > 0 then 1 else -1
        yours = (vx * at.dy - vy * at.dx) * to
        its = -(bvx * at.dy - bvy * at.dx) * to
    end
    r.rel = math.max(rel, r.rel - 25 * dt)
    r.your_part = math.max(yours, r.your_part - 15 * dt)
    r.its_part = math.max(its, r.its_part - 15 * dt)
    if d < 9 then
        local ok, now = try("ENTITY::IS_ENTITY_TOUCHING_ENTITY", "h,h->b", you, car)
        if ok and now == true and not r.touching and clock - r.hit_at > 0.8 then
            local mine = r.your_part >= r.its_part
            local dmg = TUNE.dmg_min + math.max(r.rel - TUNE.dmg_from_v, 0) * TUNE.dmg_per_v
            dmg *= (if mine then TUNE.dmg_yours else TUNE.dmg_its) / TUNE.tough
            if clock - r.dropped_at < 0.4 then
                dmg = math.max(dmg - r.dropped, 0)
                r.dropped = 0
            end
            r.hp -= dmg
            if not mine then
                r.hp = math.max(r.hp, TUNE.out + 5) -- its own rams never finish it
            end
            r.hit_at = clock
            if mine then
                r.hurt_at = clock
                r.flee_until = clock + 2.0
                r.gap = math.max(gap, 0) + TUNE.flee
            else
                hurt_you(r.rel * TUNE.dmg_you * (1 + 0.6 * Slow.risk), true)
            end
            r.loose_until = clock + (if mine then 0.7 else 0.25)
            taken_hits += 1
            if TUNE.rumble > 0 then
                soft("PAD::SET_CONTROL_SHAKE", "i32,i32,i32->", 0, 90 + math.floor(math.min(r.rel, 15) * 10), math.floor(math.min(60 + r.rel * 12, 220) * TUNE.rumble))
            end
            if r.hp <= TUNE.out then
                r.how = if math.abs(gap) > 3.4 then "Shunt" else "Slam"
                wreck(r, true, "hit")
                return attackers
            end
            local duel = Calls.hit(car, mine)
            Calls.sparks(car, r.rel)
            if mine then
                if math.abs(gap) > 3.4 and r.rel > 3 then
                    r.how = "Shunt"
                    if not duel then
                        Calls.say("Ram")
                    end
                elseif math.abs(gap) <= 3.4 and r.rel > 4 then
                    r.how = "Slam"
                    if not duel then
                        Calls.say("Slam")
                    end
                end
                shove(r, at, if across > 0 then TUNE.shove_v else -TUNE.shove_v)
            elseif not duel and r.rel > 3 then
                Calls.say(if r.rel > 8 then "Shunt" else "Nudge") -- it hit you
            end
            if r.mode == "ram" or r.mode == "pit" then
                set_mode(r, "rest")
            end
        end
        r.touching = ok and now == true
        if r.touching then
            r.met_at = clock
        end
        if r.touching then
            touch_at = clock
        end
    else
        r.touching = false
    end
    Calls.pass(car, gap, across, v - bv, r.touching, false)
    -- Side by side and staying in touch: against a wall it is a grind, which hurts it; otherwise rubbing.
    if r.touching and math.abs(gap) < 4.5 then
        r.touch_for += dt
        local walled = at.half - math.abs(at.lat) < 2.4 and at.lat * across > 0
        if walled then
            r.hp -= TUNE.grind / TUNE.tough * dt
            r.hurt_at = clock
            if r.hp <= TUNE.out then
                wreck(r, true, "grind")
                return attackers
            end
        end
        if not r.said and r.touch_for > 0.5 then
            r.said = true
            Calls.say(if walled then "Grind" else "Rubbin'")
        end
    else
        r.touch_for = math.max(r.touch_for - dt, 0)
        if r.touch_for == 0 then
            r.said = false
        end
    end

    -- Sent into something nose first: its front is stopped within a moment, far harder than any braking.
    r.peak = math.max(bv, r.peak - (TUNE.brake + 12) * dt)
    if bv > 5 and bv >= r.peak - 1.5 then
        local h = heading(car)
        r.nose = (bvy * math.cos(h) - bvx * math.sin(h)) / bv > 0.7
    end
    if r.nose and r.peak > 11 and r.peak - bv > 8 and bv < 0.55 * r.peak and clock - r.placed_at > 1 then
        local since = clock - math.max(r.hurt_at, r.met_at)
        local into_you = clock - r.met_at < 0.4 and (gap < 0 or r.its_part > r.your_part) -- it drove into you: no takedown
        r.peak = bv
        if since < TUNE.send_s and not into_you then
            wreck(r, true, "head-on")
            return attackers
        end
    end

    -- Crashes. Only your doing counts as a wreck; anything else just puts it back in the race.
    r.v_slow = math.max(bv, r.v_slow - 14 * dt)
    local _, over = try("VEHICLE::_IS_VEHICLE_ROLLED_OVER", "h->b", car)
    local crashed = clock - r.placed_at > 1 and (over == true or (r.v_slow - bv > 12 and bv < 0.6 * r.v_slow))
    if crashed and clock - r.hurt_at < TUNE.credit_s then
        wreck(r, true, "crashed")
        return attackers
    end
    r.stuck = if bv < 6 and v > 15 then r.stuck + dt else 0
    r.off = if math.abs(at.lat) > at.half + 2.5 or math.abs(bz - at.z) > 5 then r.off + dt else 0
    r.behind = if r.role == "race" and gap < -8 then r.behind + dt else 0
    local astray = r.off > (if clock - math.max(r.hurt_at, r.met_at) < TUNE.send_s then 2.5 else 0.5)
    local trouble = crashed or r.stuck > 1.2 or astray
    if trouble or ((gap > 260 or gap < -130) and math.abs(here.lat) < here.half + 4) then
        if clock - r.placed_at <= 1 then
            return attackers
        end
        if not Sight.sees(car, 260) then
            r.lost = nil
            back += 1
            r.role = ""
            bring(r, next_role())
            return attackers
        end
        -- In front of your eyes nothing vanishes: what crashed stays there as a wreck, the rest gets a few seconds to sort itself out.
        if trouble then
            r.lost = (r.lost or 0) + dt
            if crashed or r.lost > 4 then
                wreck(r, false, "by itself")
                return attackers
            elseif astray then
                return attackers
            end
        end
    else
        r.lost = nil
    end

    if r.role == "chase" and gap > 14 then
        r.role, r.gap = "race", gap -- it shot past you: now it is one to catch
        set_mode(r, "run")
    end
    local want_v, want_lat = v, r.want_lat
    vary(r, dt, gap)
    local wander, pace = r.wander * TUNE.vary, r.pace * TUNE.vary
    if r.role == "race" then
        -- Ahead of you. Runs at a set distance that shrinks while you are chasing, so you always catch it.
        if r.behind > 0.8 and (count_role("chase") < TUNE.pack - TUNE.racers + 1 or not Sight.sees(car, 200)) then
            if count_role("chase") < TUNE.pack - TUNE.racers + 1 then
                r.role = "chase"
                set_mode(r, "rest")
            else
                r.role = ""
                bring(r, "race")
            end
            return attackers
        end
        if v > 20 and clock > r.flee_until then
            r.gap = math.max(r.gap - (TUNE.catch_v + TUNE.slower * v) * dt, -2)
        end
        local third = TUNE.ahead_3 + (TUNE.ahead_fast - TUNE.ahead_3) * math.clamp((v - 40) / 15, 0, 1)
        want_v = v + pace + math.clamp((math.max(r.gap, if r.slot == 1 then TUNE.ahead_1 elseif r.slot == 2 then TUNE.ahead_2 else third + (r.slot - 3) * 30) + (if gap > 12 then wander else 0) - gap) * (if clock < r.flee_until then 1.2 else 0.5), -TUNE.ease_v, if clock < r.flee_until then 16 else 10)
        if v > 40 and gap > 16 and clock > r.flee_until then
            want_v = math.min(want_v, v * (1 - TUNE.slower))
        end
        if r.slot <= 2 and gap < 16 then
            -- Down beside you, one on each side, within reach for a slam. Now and then it leans on you first.
            local side = r.beside
            if math.abs(here.lat + side * TUNE.beside) > at.half - 1.2 then
                side = -side -- no room there
            end
            want_lat = here.lat + side * TUNE.beside
            if math.abs(gap) < 3.5 and math.abs(across) < 4.5 and r.t > 4 then
                r.t = 0
                shove(r, at, if across > 0 then -TUNE.slam_v * 0.6 else TUNE.slam_v * 0.6)
            end
        elseif gap > 14 or gap < 3 then
            -- Its own line, changing now and then.
            if r.t > 3 + r.id % 3 then
                r.t = 0
                want_lat = (math.random() * 2 - 1) * (at.half - 2)
            end
            if math.abs(gap) < 4 and math.abs(across) < 4.5 and r.t > 1.2 then
                -- You are next to it: it pushes back.
                r.t = 0
                shove(r, at, if across > 0 then -TUNE.slam_v * 0.6 else TUNE.slam_v * 0.6)
            end
        else
            -- You are on its bumper: it moves over to block you, a little late.
            want_lat = r.want_lat + math.clamp(here.lat - r.want_lat, -TUNE.block_v * dt, TUNE.block_v * dt)
        end
    else
        -- Behind you, like a police chase: follow, then ram the back or come alongside and slam.
        local place_back = if r.slot == 1 then -TUNE.behind_1 else -TUNE.behind_2 - (r.slot - 2) * 25
        if r.mode == "follow" or r.mode == "rest" then
            r.side = if across >= 0 then 1 else -1
            want_v = v + pace + math.clamp((place_back + wander * 0.6 - gap) * 0.6, -8, 18)
            want_lat = here.lat + r.side * 2.6
            if r.mode == "rest" and r.t > TUNE.rest_s * (1 - 0.7 * Slow.risk) then
                set_mode(r, "follow")
            elseif r.mode == "follow" and (r.slot == 1 or Slow.risk > 0.4) and r.t > (1 + r.id % 2) * (1 - 0.7 * Slow.risk) and gap > -45 and (v > 14 or Slow.risk > 0)
                and attackers < TUNE.attackers + math.floor(Slow.risk * 2 + 0.5) then
                set_mode(r, if math.random() < 0.45 then "ram" else "pit")
                attackers += 1
            end
        elseif r.mode == "ram" then
            want_v = v + TUNE.ram_v + 6 * Slow.risk
            want_lat = here.lat
        else -- pit: next to your back wheel, then into you
            if math.abs(here.lat + r.side * 2.9) > here.half - 1.2 then
                r.side = -r.side -- no room on that side
            end
            want_v = v + math.clamp((-1.5 - gap) * 1.2, -8, 16)
            want_lat = here.lat + r.side * 2.9
            if math.abs(gap + 1.5) < 2.2 and math.abs(across) < 4 and across * r.side > 0 then
                slams += 1
                shove(r, at, -r.side * TUNE.slam_v)
                r.loose_until = clock + 0.45
                set_mode(r, "rest")
            end
        end
        if (r.mode == "ram" or r.mode == "pit") and r.t > TUNE.attack_s then
            set_mode(r, "rest")
        end
    end
    r.want_lat = want_lat
    if r.mode ~= "ram" then
        want_lat = avoid(r, want_lat, at)
    end
    if r.task_t > 0.8 then
        order(r)
    end
    local _, wheels = try("VEHICLE::IS_VEHICLE_ON_ALL_WHEELS", "h->b", car)
    if clock - r.placed_at > 0.5 then
        steady(car, at.s)
        slide(car, at, not r.touching and clock > r.loose_until and (math.abs(at.s - here.s) > 6 or math.abs(at.lat - here.lat) > 2.8))
    end
    local sent = r.off > 0 and clock - math.max(r.hurt_at, r.met_at) < TUNE.send_s -- pushed off the road: it goes where you sent it
    if wheels == true and clock > r.loose_until and not r.touching and not sent then
        drive_line(r, at, math.clamp(want_v, if r.role == "chase" then math.clamp(v, 3, TUNE.min_v) else TUNE.min_v, TUNE.top_v), want_lat, dt) -- chasers stay behind you, however slow you are
    end
    if bv > want_v then
        r.v_slow = math.min(r.v_slow, bv + 3) -- slowing down on purpose is no crash
    end
    return attackers
end

function Slow.step(dt: number, v: number)
    if down_at ~= nil or TUNE.slow_v <= 0 then
        Slow.t = 0
    elseif clock > safe_until then
        local slow = v < math.min(TUNE.slow_v, corner_v(here.s) * 0.7)
        Slow.t = if slow then math.min(Slow.t + dt, TUNE.slow_s + TUNE.slow_full) else math.max(Slow.t - 3 * dt, 0)
    end
    Slow.risk = math.clamp((Slow.t - TUNE.slow_s) / TUNE.slow_full, 0, 1)
end

local FIRE_ENGINE = "0x9F174535F0776A5B"
local sweep_t = 0.0
-- What isn't part of the race: a few cars may drive on the track. Whatever only stands there far away, or would be run over by a rival out of your sight, goes away.
function Traffic.see(e: string, at: At, mission: boolean, old: { [string]: Other }): boolean
    local gap = at.s - here.s
    local vx, vy = vel(e)
    local was = old[e]
    local c = { s = at.s, lat = at.lat, v = vx * at.dx + vy * at.dy, t = clock, still = 0.0 }
    c.still = if math.abs(c.v) < 2 then (if was ~= nil then was.still else 0) + 0.6 else 0
    if mission or (gap < 110 and gap > -20) then
        Traffic.list[e] = c
        return true
    end
    for _, r in rivals do
        local ds = c.s - r.s
        if ds > -6 and ds < 10 + math.max(r.v - c.v, 0) * 0.8 and math.abs(c.lat - r.lat) < 2.6 then
            return false
        end
    end
    if c.still > 4 then
        return false
    end
    Traffic.list[e] = c
    return true
end
local function sweep(dt: number, x: number, y: number, z: number)
    sweep_t += dt
    if sweep_t < 0.6 then
        return
    end
    sweep_t = 0
    local ours = { [you :: string] = true }
    for _, list in { rivals, wrecks } do
        for _, r in list do
            ours[r.car] = true
        end
    end
    local old = Traffic.list
    Traffic.list = {}
    local set = N("ITEMSETS::CREATE_ITEMSET", "b->i32", true)
    N("ENTITY::_GET_ENTITIES_NEAR_POINT", "v3,f32,i32,i32->i32", x, y, z, 260.0, set, 2)
    for i = 0, N("ITEMSETS::GET_ITEMSET_SIZE", "i32->i32", set) - 1 do
        local e = N("MISC::_GET_ENTITY_FROM_ITEM", "i32->h", N("ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET", "i32,i32->i32", i, set))
        if vise.native.handle_valid(e) and not ours[e] then
            local ex, ey, ez = pos(e)
            local at = locate(ex, ey, here.s + 60)
            if math.abs(at.lat) < at.half + 1 and math.abs(ez - at.z) < 5 and at.s > here.s - 40 and at.s < TRACK_M - 1 then
                local model = string.upper(tostring(N("ENTITY::GET_ENTITY_MODEL", "h->u64", e)))
                local mission = N("ENTITY::IS_ENTITY_A_MISSION_ENTITY", "h->b", e) == true
                local engine = model == string.upper(FIRE_ENGINE)
                if Traffic.open and TUNE.traffic > 0 and not engine and Traffic.see(e, at, mission, old) then
                    continue
                end
                if not mission or engine then
                    hide(e)
                    cleared += 1
                end
            end
        end
    end
    N("ITEMSETS::DESTROY_ITEMSET", "i32->", set)
end

local FADE_ID = 0x52565331
local fading = false
local function fade_in()
    if fading then
        fading = false
        try("CAMERA::_REVOKE_SCREEN_FADE_OUT", "u32,i32,i32->", FADE_ID, 400, 0x15)
    end
end

local function fade_out()
    if fading then
        return
    end
    fading = true
    try("CAMERA::_INITIATE_SCREEN_FADE_OUT", "i32,i32,i32,i32,i32,b,i32,i32->", FADE_ID, 350, 0, 0, 0, false, 0, 0)
end

-- Your own crashes: a hard one, or damage from walls and rivals adding up, wrecks you. You watch it for a moment and are
-- back on the route, repaired and rolling. The route stays as it was at the start: stray too far and you are put back on it.
local fast_v, still_for, off_for, before_v, clean_at = 0.0, 0.0, 0.0, 0.0, 0.0
local wedged = 0.0 -- seconds with the pedal down and the car not moving
local Respawn = { at = nil :: number?, placed = false, v = 0.0, hold = 1.0, s = 0.0, quiet = 0.0 }
-- Straight, wide and slow to reach is good: looked for around the last place you drove properly, rather behind it than ahead.
function Respawn.spot(): number
    local best, most = good_s, -math.huge
    for d = -80, 30, 10 do
        local s = good_s + d
        if s > 20 and s < TRACK_M - 180 then
            local slowest = 45.0
            for ahead = 0, 90, 10 do
                slowest = math.min(slowest, corner_v(s + ahead))
            end
            local _, _, _, _, half = track_at(s, 0)
            local worth = slowest + half * 2 - math.abs(d) * 0.15
            if worth > most then
                best, most = s, worth
            end
        end
    end
    return best
end
-- Black, a moment of rest, and you are back on the road with the others well away. hold: seconds of black.
function Respawn.begin(v: number, hold: number)
    Respawn.at, Respawn.placed, Respawn.v, Respawn.hold = clock, false, v, hold
    After.on = false
    down_at = down_at or clock
    fade_out()
end
function Respawn.step()
    local car = you :: string
    local t = clock - (Respawn.at :: number)
    if t < 0.45 then
        return
    end
    if not Respawn.placed then
        Respawn.placed = true
        takedown_view_end()
        Respawn.s = Respawn.spot()
        local x, y, z, h = track_at(Respawn.s, 0)
        repair(car)
        place(car, x, y, z, h, 0)
        try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", car, true)
        here = locate(x, y, Respawn.s)
        good_s = Respawn.s
        Traffic.clear(Respawn.s - 20, Respawn.s + 90)
        return
    end
    if t < 0.45 + Respawn.hold then
        return
    end
    Respawn.at = nil
    local x, y, z, h = track_at(Respawn.s, 0)
    local v = math.min(math.max(Respawn.v, 22), corner_v(Respawn.s))
    here, your_v = locate(x, y, Respawn.s), v
    for i = #wrecks, 1, -1 do
        let_go(wrecks[i])
        table.remove(wrecks, i)
    end
    local moved = 0
    for _, r in rivals do
        if alive(r.car) and r.s > here.s - 40 and r.s < here.s + 55 then
            bring(r, r.role)
            moved += 1
        end
    end
    try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", car, false)
    place(car, x, y, z, h, v)
    prepare_car(car)
    Look.till = clock + TUNE.forward + 0.4 -- the black fades meanwhile
    fast_v, still_for, off_for, down_at = 0, 0, 0, nil
    your_hp, safe_until, Respawn.quiet = TUNE.your_hp, clock + 3.0, clock + 4.0
    if Lives.left == 1 then
        Broken.show(car, 2, if math.random() < 0.5 then 1 else 0)
    end
    if Lives.warn then
        Lives.warn = false
        if not Banner.show("critical", true) then
            title("Critical damage", "", 3)
        end
    end
    fade_in()
end

-- Your own wreck, seen from the front: the camera drives ahead of the car and looks back at it.
local Front = { cam = nil :: any, way = 0.0, at = 0.0, old = false }
function Front.spot(x: number, y: number, z: number, way: number, far: number): (number, number, number)
    local dx, dy = -math.sin(way), math.cos(way)
    local hx, hy = probe(x, y, z + 0.8, x + dx * (far + 0.6), y + dy * (far + 0.6), z + 0.9)
    if hx ~= nil then
        far = math.max(math.sqrt((hx - x) ^ 2 + (hy - y) ^ 2) - 0.6, 0)
    end
    return x + dx * far, y + dy * far, far
end
function Front.begin(car: string, vx: number, vy: number)
    if TUNE.wreck_cam <= 0 then
        return
    end
    local x, y, z = pos(car)
    local ahead = if vx * vx + vy * vy > 16 then math.atan2(-vx, vy) else heading(car)
    local best, most = ahead, 0.0
    for _, turn in { 0.35, -0.35, 0.8, -0.8, 1.4, -1.4, 2.2, -2.2, 3.1 } do -- as much from the front as walls allow
        local _, _, far = Front.spot(x, y, z, ahead + turn, 7)
        if far > most + 0.5 then
            best, most = ahead + turn, far
        end
        if most > 6 then
            break
        end
    end
    if most < 3 then
        return
    end
    Front.way, Front.at, Front.old = best, clock, false
    camera_off()
    pcall(function()
        cam = N("CAMERA::CREATE_CAMERA", "u32,b->i32", vise.joaat("DEFAULT_SCRIPTED_CAMERA"), true)
        N("CAMERA::SET_CAM_FOV", "i32,f32->", cam, 50.0)
        N("CAMERA::SET_CAM_ACTIVE", "i32,b->", cam, true)
        N("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
    end)
    Front.cam = cam
    Front.step(car)
end
function Front.step(car: string)
    if cam == nil or cam ~= Front.cam then
        return
    end
    local x, y, z = pos(car)
    local cx, cy, far = Front.spot(x, y, z, Front.way, 7.2 - 0.6 * math.min(clock - Front.at, 3))
    local cz = z + 0.7
    local _, _, ground = probe(cx, cy, z + 1.5, cx, cy, z - 6)
    if ground ~= 0 then
        cz = math.max(math.min(cz, ground + 1.6 + math.max(z - ground - 1.5, 0) * 0.6), ground + 0.45) -- low above the road, a bit higher when the car flies
    end
    if far < 2.5 then
        cz += 1.8
    end
    for _, r in rivals do -- over a car that comes by, not through it
        if alive(r.car) then
            local bx, by, bz = pos(r.car)
            local near = math.clamp((7 - math.sqrt((bx - cx) ^ 2 + (by - cy) ^ 2)) / 3.5, 0, 1)
            cz = math.max(cz, cz + (bz + 1.9 - cz) * near * near * (3 - 2 * near))
        end
    end
    move_cam(cx, cy, cz, x, y, z + 0.2, not Front.old)
    Front.old = true
end

-- Wrecking Ball: while you are wrecked the stick pushes your flying car sideways, as you see it on the screen. A rival you hit with it is a
-- takedown for the medals. No life back.
function After.hit() -- time to see it
    if After.more < 1.5 and down_at ~= nil then
        local add = math.min(math.max(1.8 - (down_at + TUNE.down_s - clock), 0), 1.5 - After.more)
        After.more += add
        down_at += add
    end
    slow_until = math.max(slow_until or 0, clock + 1.4)
    time_scale(TUNE.down_slow)
end
function After.begin()
    After.on = TUNE.after > 0 and Lives.left > 0
    After.used, After.more, After.v, After.n, After.from = 0, 0, before_v, 0, clock
    table.clear(After.near)
    for _, r in rivals do
        local ok, now = try("ENTITY::IS_ENTITY_TOUCHING_ENTITY", "h,h->b", you, r.car)
        After.near[r.car] = ok and now == true or clock - r.met_at < 0.4 -- it just hit you: it has to get clear of you first
    end
end
function After.step(dt: number, car: string)
    if not After.on or down_at == nil or Respawn.at ~= nil then
        return
    end
    local got, stick = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, STEER)
    local push = if got and type(stick) == "number" and math.abs(stick) > 0.15 then stick else 0
    -- To the right on the screen: from the front that is the other way round.
    local rx, ry = -math.sin(Front.way + math.pi / 2), math.cos(Front.way + math.pi / 2)
    if cam == nil or cam ~= Front.cam then
        local h = Front.way - math.pi / 2
        rx, ry = -math.sin(h), math.cos(h)
    end
    local vx, vy, vz = vel(car)
    Banner.push = push
    if push ~= 0 then
        After.used += dt
        local side = vx * rx + vy * ry
        local more = math.clamp(push * TUNE.after - side, -14 * dt, 14 * dt)
        if more * push > 0 then
            vx += rx * more
            vy += ry * more
        end
    end
    local _, _, z = pos(car)
    local down = if z - here.z > 1.6 then math.min(vz, 3) - 9 * dt else math.min(vz, 5) -- not over the roofs of the others
    if push ~= 0 or down < vz then
        try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, vx, vy, down)
    end
    for i = #rivals, 1, -1 do
        local r = rivals[i]
        local ok, now = try("ENTITY::IS_ENTITY_TOUCHING_ENTITY", "h,h->b", you, r.car)
        if ok and now ~= true then
            After.near[r.car] = false
        elseif ok and After.near[r.car] ~= true and After.used > 0.15 then
            wreck(r, true, "wreckingball")
        end
    end
end

local function wreck_you(why: string)
    local car = you :: string
    down_at = clock
    your_wrecks += 1
    Combo.at = -100 -- your own wreck ends a combo
    Lives.left -= 1
    Broken.show(car, 3, 0)
    Lives.warn = Lives.left == 1
    local by = clock - hit_you_at < 3
    takedown_view_end()
    slow_until = clock + TUNE.down_s
    time_scale(TUNE.down_slow)
    local vx, vy, vz = vel(car)
    local h = heading(car)
    try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, vx, vy, vz + 4.0)
    local side = if math.random() < 0.5 then 1 else -1
    soft("ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->", car, -math.sin(h) * side * 4.5, math.cos(h) * side * 4.5, side * 2.0)
    soft("PAD::SET_CONTROL_SHAKE", "i32,i32,i32->", 0, 400, 220)
    Front.way = if vx * vx + vy * vy > 16 then math.atan2(-vx, vy) else h
    Front.begin(car, vx, vy)
    After.begin()
    if After.on then
        down_at += TUNE.after_s
        slow_until = clock + TUNE.down_s + TUNE.after_s
    end
    Effects.start(if by then "takendown" else "wrecked", 1)
    if Banner.show(if by then "takendown" else "wrecked", true) then
        if shown ~= nil then
            pcall(vise.gameui.cancel, shown)
            shown = nil
        end
    else
        title(if by then "Taken down" else "Wrecked", "", 2)
    end
end

-- The last life: no more protection, the car goes up and the game does the rest (WASTED, the hospital).
function Lives.blow()
    local t = clock - (down_at or clock)
    if Lives.stage == 0 and t > 0.7 then
        Lives.stage = 1
        for _, e in { you :: string, me() } do
            try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", e, false)
        end
        try("VEHICLE::EXPLODE_VEHICLE", "h,b,b,h->", you, true, false, me())
    elseif Lives.stage == 1 and t > 2.5 then
        Lives.stage = 2
        if not dead(me()) then
            try("ENTITY::SET_ENTITY_HEALTH", "h,i32,h,b,b->", me(), 0, me(), false, false)
        end
    end
end

-- Whether a rival or a fresh wreck is right ahead of you or beside you: then it took the blow, not you.
local function cushioned(): boolean
    for _, list in { rivals, wrecks } do
        for _, r in list do
            local gap = r.s - here.s
            if gap > -3 and gap < 9 and math.abs(r.lat - here.lat) < 3.2 and (list == rivals or clock - r.dead_at < 4) then
                return true
            end
        end
    end
    return false
end

local function recover(dt: number, x: number, y: number, z: number, v: number)
    if down_at ~= nil then
        for _, n in { "INPUT_VEH_ACCELERATE", "INPUT_VEH_BRAKE" } do
            try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, vise.joaat(n), true)
        end
        if Respawn.at ~= nil then
            Respawn.step()
            return
        end
        if Lives.left <= 0 and TUNE.wasted == 1 then
            Lives.blow()
        end
        if clock - down_at > TUNE.down_s then
            if Lives.left <= 0 then
                if TUNE.wasted ~= 1 or clock - down_at > 9 then
                    Lives.over = true -- tick() ends the race
                end
            else
                Respawn.begin(before_v * 0.7, 1.0)
            end
        end
        return
    end
    if clock > clean_at then -- a blast next to you blackens your car
        clean_at = clock + 1
        soft("ENTITY::SET_ENTITY_RENDER_SCORCHED", "h,b->", you, false)
    end
    local free = clock - touch_at > 0.4
    for _, r in rivals do
        if math.abs(r.s - here.s) < 6 and math.abs(r.lat - here.lat) < 2.8 then
            free = false
        end
    end
    local kept = slide(you :: string, here, free)
    if kept ~= nil then
        v, fast_v = kept, kept
    end
    local drop = game_took(you :: string)
    if drop > 0 and clock > safe_until then
        your_drop = if clock - your_drop_at < 0.4 then your_drop + drop else drop
        your_drop_at = clock
        your_hp -= drop
    end
    your_hp = math.min(your_hp + TUNE.heal * (1 - Slow.risk) * dt, TUNE.your_hp)
    -- A crash takes the speed away at once; braking doesn't.
    fast_v = math.max(v, fast_v - 16 * dt)
    local lost = fast_v - v
    if lost > 1 then
        before_v = fast_v
    else
        before_v = v
    end
    local limit = math.max(TUNE.crash_v, fast_v * TUNE.crash_part) + (if clock - touch_at < 0.4 then 6 else 0) -- running into a rival costs speed too
    local _, over = try("VEHICLE::_IS_VEHICLE_ROLLED_OVER", "h->b", you)
    still_for = if v < 5 and over == true then still_for + dt else 0
    if lost > limit and clock > safe_until and cushioned() then
        hurt_you(math.min(lost, 25) * TUNE.dmg_wall * 0.5, false)
        fast_v = v
        safe_until = clock + 1.5 -- you stand still because of it: nobody behind you profits from that
    elseif lost > limit and clock > safe_until then
        wreck_you("crash")
        return
    elseif lost > 4 and clock - touch_at > 0.4 then
        hurt_you(lost * TUNE.dmg_wall, false)
        fast_v = v
    end
    if your_hp <= TUNE.out then
        wreck_you(if clock - hit_you_at < 3 then "rival" else "damage")
        return
    elseif still_for > TUNE.reset_s or dead(you :: string) then
        wreck_you("on its roof")
        return
    end
    local tx, ty = track_at(here.s, 0)
    local far = (x - tx) ^ 2 + (y - ty) ^ 2 > TUNE.leash ^ 2
    off_for = if far then off_for + dt else 0
    if off_for > 0.2 then
        Respawn.begin(v * 0.8, 0.3)
        return
    end
    -- Stuck on something: back on the road, for free. Both pedals at once only spins the wheels.
    local _, gas = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, GAS_PEDAL)
    local _, brake = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, BRAKE_PEDAL)
    local push = ((gas or 0) > 0.5) ~= ((brake or 0) > 0.5)
    wedged = if push and v < 1.5 and clock > safe_until then wedged + dt else 0
    if wedged > 4 then
        wedged = 0
        Respawn.begin(0, 0.3)
    end
end

-- The start: the car rolls by itself, two low shots of its front, one along its side, then it is yours.
local Intro = (function()
    local M = { left = 0.0, ending = 0.0, seen = 0, t = 0.0, halt = 0.0, menu = nil :: number?, tries = 0, picked = false, still = false }
    local function shots(part: number)
        if cam == nil then
            return
        end
        local x, y, z = pos(you :: string)
        local h = heading(you :: string)
        local fx, fy, rx, ry = -math.sin(h), math.cos(h), math.cos(h), math.sin(h)
        local ahead, side, up, to = 5.0, 2.6, 0.1, 0.8 -- in metres from the car; to: the point it looks at, ahead of the middle
        if part > 0.68 then
            ahead, side, up, to = -1.2, 2.3, 0.0, 6.0
        elseif part > 0.36 then
            ahead, side = 5.4, -2.2
        end
        side += (part - 0.5) * 0.8 -- a slow glide
        move_cam(x + fx * ahead + rx * side, y + fy * ahead + ry * side, z + up, x + fx * to, y + fy * to, z + 0.2, M.seen ~= to + ahead)
        M.seen = to + ahead
    end
    local function cut()
        camera_off()
        M.seen = 0
        pcall(function()
            cam = N("CAMERA::CREATE_CAMERA", "u32,b->i32", vise.joaat("DEFAULT_SCRIPTED_CAMERA"), true)
            N("CAMERA::SET_CAM_FOV", "i32,f32->", cam, 45.0)
            N("CAMERA::SET_CAM_ACTIVE", "i32,b->", cam, true)
            N("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
        end)
    end
    function M.begin()
        if TUNE.intro <= 0 then
            return
        end
        M.left = TUNE.intro
        safe_until = clock + TUNE.intro + 1
        cut()
    end
    function M.step(dt: number)
        if M.left <= 0 then
            return
        end
        M.left -= dt
        if M.left <= 0 then
            M.left = 0
            camera_off()
            title("Go!", "", 1)
            return
        end
        shots(1 - M.left / TUNE.intro)
    end
    -- Over the line: the same shots again with the result, while the others drive on.
    function M.finish(lost: boolean?): boolean
        if TUNE.outro <= 0 then
            return false
        end
        takedown_view_end()
        for i = #wrecks, 1, -1 do
            let_go(wrecks[i])
            table.remove(wrecks, i)
        end
        M.ending, down_at = TUNE.outro, nil
        M.t, M.menu, M.tries, M.picked, M.still = 0, nil, 0, false, false
        safe_until = clock + 3600 -- until you choose
        local car = you :: string
        local x, y, z, h = track_at(math.min(here.s, TRACK_M - 110), 0)
        repair(car)
        place(car, x, y, z, h, 12)
        here = locate(x, y, math.min(here.s, TRACK_M - 110))
        M.halt = here.s + 90
        cut()
        local secs = math.floor(Board.ms / 1000)
        local best = not lost and Results.save(Goals.level(), takedowns, secs)
        title(if lost then "Out of lives" else Goals.medal(), string.format("%s%d takedown%s - wrecked %d time%s - %d:%02d", if best then "New best - " else "", takedowns, if takedowns == 1 then "" else "s",
            your_wrecks, if your_wrecks == 1 then "" else "s", secs // 60, secs % 60), 60)
        log("finish: " .. (if lost then "out of lives, " else "") .. Goals.result())
        return true
    end
    -- The car rolls to a stop and the shots go round until you choose, lower right: 1 = on with the game, 2 = the same race again.
    function M.end_step(dt: number): number?
        M.t += dt
        if M.picked then
            return nil
        end
        if M.menu == nil and M.t > 1.2 and M.tries < 3 then -- not at once: you still have your thumbs on the buttons
            M.tries += 1
            local ok, id, why = pcall(vise.gameui.group, "", { "Continue", "Restart" })
            M.menu = if ok and type(id) == "number" then id else nil
            if M.menu == nil then
                log("no menu after the race: " .. tostring(if ok then why else id))
            end
        elseif M.menu ~= nil then
            local ok, pick, why = pcall(vise.gameui.group_poll, M.menu)
            if ok and type(pick) == "number" and pick >= 1 then
                M.menu, M.picked = nil, true
                return pick
            elseif ok and pick == false and why == "not_found" then
                M.menu = nil
            end
        elseif M.t > TUNE.outro then
            M.picked = true
            return 1
        end
        shots(M.t % 8 / 8)
        local car = you :: string
        for _, n in { "INPUT_VEH_ACCELERATE", "INPUT_VEH_BRAKE", "INPUT_VEH_HANDBRAKE", "INPUT_VEH_EXIT" } do
            try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, vise.joaat(n), true)
        end
        local go = math.clamp((M.halt - here.s) / 3, 0, 12)
        if go > 0.7 and M.t < 25 then
            hold_line(car, here, go, here.lat, dt)
        elseif not M.still then
            M.still = true
            try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", car, true)
        end
        for i = #rivals, 1, -1 do
            local r = rivals[i]
            local bx, by = pos(r.car)
            local at = locate(bx, by, r.s)
            r.s, r.lat = at.s, at.lat
            if not alive(r.car) or at.s > TRACK_M - 15 or at.s < here.s - 60 then
                table.remove(rivals, i)
                let_go(r)
            else
                hold_line(r.car, at, 32, if math.abs(at.lat - here.lat) < 3 and at.s < here.s + 12 then here.lat + 4 * r.beside else at.lat, dt)
            end
        end
        return nil
    end
    function M.close()
        if M.menu ~= nil then
            pcall(vise.gameui.group_close, M.menu)
            M.menu = nil
        end
        if M.ending > 0 and shown ~= nil then -- the result
            pcall(vise.gameui.cancel, shown)
            shown = nil
        end
        if M.still and alive(you) then
            try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", you, false)
        end
        M.left, M.ending, M.still = 0, 0, false
    end
    return M
end)()

-- A short cut to black, and you are at s metres on the track at this speed. False when stopped meanwhile.
local function jump(s: number, v: number, mine: number): boolean
    fade_out()
    if not wait_frames(14, mine) then
        return false
    end
    local car = you :: string
    local x, y, z, h = track_at(s, 0)
    local ox, oy = pos(car)
    local far = (x - ox) ^ 2 + (y - oy) ^ 2 > 300 * 300 -- the same race again: the world there has to load first
    place(car, x, y, z, h, 0)
    try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", car, true)
    here = locate(x, y, s)
    good_s = s
    for i = 1, if far then 900 else 60 do
        if not wait_frames(1, mine) then
            try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", car, false)
            return false
        end
        if i % 25 == 0 then -- the ground turns up a moment after you do
            place(car, x, y, z, h, 0)
            if far and i >= 175 and probe(x, y, z + 3, x, y, z - 6) ~= nil then
                break
            end
        end
    end
    if not ready_crew(mine) then
        try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", car, false)
        return false
    end
    try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", car, false)
    try("VEHICLE::SET_VEHICLE_FIXED", "h->", car)
    prepare_car(car)
    place(car, x, y, z, h, v)
    your_v = v
    Look.till = clock + TUNE.forward + 0.4
    fast_v, still_for, off_for, down_at = 0, 0, 0, nil
    your_hp, safe_until = TUNE.your_hp, clock + 2.0
    try("TASK::CLEAR_PED_TASKS", "h->", me())
    fade_in()
    return true
end

----------------------------------------------------------------------------
-- Start, stop, every frame
----------------------------------------------------------------------------

local function say(text: string)
    pcall(function()
        GameUI.notice("toast", "", text, { seconds = 4 })
    end)
end

-- After a race the hidden drivers are deleted, and cars and models handed back to the game. A car it keeps is found and used again next time.
local function pack_up()
    local cars, drivers = 0, 0
    for _, list in { crew, spare } do
        for _, r in list do
            if r.ped ~= nil and alive(r.ped) then
                remove_ped(r.ped)
                drivers += 1
            end
            if alive(r.car) then -- not handed back: the game shows it again then, and it would stay under the ground
                local b = buffer.create(16)
                buffer.writestring(b, 0, r.car)
                soft("ENTITY::DELETE_ENTITY", "buf->", b)
                cars += 1
            end
        end
    end
    for _, p in old_drivers do
        remove_ped(p)
    end
    crew, spare, old_drivers = {}, {}, {}
    for _, m in { DRIVER, table.unpack(MODELS) } do
        soft("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", m)
    end
end

local Closing = {} :: { [string]: () -> () }
local function stop(why: string)
    if not on and not env_on then
        return
    end
    run += 1
    on, busy = false, false
    Banner.stop()
    Effects.stop()
    Intro.close()
    Respawn.at, Respawn.quiet = nil, 0
    Board.close()
    if why ~= "again" then
        fade_in()
    end
    takedown_view_end()
    for _, list in { rivals, wrecks } do
        for _, r in list do
            let_go(r)
        end
    end
    rivals, wrecks = {}, {}
    Marks.clear()
    if Closing.sparks ~= nil then
        Closing.sparks()
    end
    if Closing.course ~= nil then
        Closing.course()
    end
    Drift.on = false
    if alive(you) then
        car_back(you :: string)
        if why ~= "wasted" then
            repair(you :: string)
            Racer.owed, Racer.owed_at = you, clock + 0.5 -- the repair works a moment later and would undo it
        end
    end
    if why == "wasted" then
        Racer.safe_till = clock + 30 -- the wreck still burns
    else
        Racer.free_riders()
    end
    try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", if alive(Racer.ped) then Racer.ped else me(), Racer.god)
    you = nil
    environment_back()
    Racer.ped = nil
    pack_up()
    log(string.format("stopped (%s): %d takedowns, %d hits, %d put back, %d cars cleared, you crashed %d times", why, takedowns, taken_hits, back, cleared, your_wrecks))
end

-- Out of the hand, not only off the screen: the game calls it closed about two seconds earlier.
function Racer.phone_out(): boolean
    local _, out = soft("PED::IS_PED_RUNNING_MOBILE_PHONE_TASK", "h,b->b", me(), false)
    return out == true
end

function Racer.black(): boolean
    return N("CAMERA::IS_SCREEN_FADED_IN", "->b") ~= true
end

function Racer.cut(): boolean
    if not on or Racer.ped == nil or Lives.stage > 0 then
        return false
    end
    local _, scene = soft("ANIMSCENE::_IS_CUTSCENE_PLAYING", "->b")
    local why = if me() ~= Racer.ped then "you switched character"
        elseif Roam.mission() then "a mission began"
        elseif scene == true then "a cutscene began"
        else nil
    if why ~= nil then
        stop(why)
    end
    return why ~= nil
end

-- An error must not leave you in half a race: VISE switches a script's tick off after the first one. So it is caught here, the race ends, and what
-- matters most is given back once more by itself, in case stop() was where it went wrong. After that the mod goes on.
local Guard = { said = {} :: { [string]: boolean }, rest = 0.0 }
function Guard.run(what: string, f: (number) -> (), dt: number)
    local ok, err = pcall(f, dt)
    if ok then
        return
    end
    local text = what .. ": " .. tostring(err)
    if not Guard.said[text] then
        Guard.said[text] = true
        log("ERROR in " .. text)
    end
    if what ~= "race" then
        return
    end
    Guard.rest = 2
    if not on and not env_on then
        busy = false
        return
    end
    local car, ped = you, Racer.ped
    local fine, more = pcall(stop, "error")
    if not fine then
        log("ERROR while stopping: " .. tostring(more))
        on, busy, you = false, false, nil
        run += 1
        pcall(Intro.close)
        pcall(fade_in)
        pcall(camera_off)
        pcall(time_scale, 1.0)
        if alive(car) then
            pcall(car_back, car :: string)
        end
        if alive(ped) then
            try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", ped, Racer.god)
        end
        pcall(Racer.free_riders)
        pcall(environment_back)
        pcall(pack_up)
        Racer.ped = nil
    end
    say("Something went wrong, the race is over")
end

local function load_models(mine: number, models: { string }): boolean
    for _, m in models do
        try("STREAMING::REQUEST_MODEL", "u64->", m)
    end
    for _ = 1, 300 do
        local all = true
        for _, m in models do
            all = all and N("STREAMING::HAS_MODEL_LOADED", "u64->b", m) == true
        end
        if all then
            return true
        end
        if not wait_frames(1, mine) then
            return false
        end
    end
    log("models did not load")
    return false
end

local Races: any = { near = nil :: number?, spot = nil :: any, held = 0.0, told = nil :: number?, armed = false, look_in = 0.0, check_in = 2.0, icons = {} :: { [number]: number }, shown = false, pinned = nil :: number?, made = {} :: { [boolean]: number }, row = nil :: number?, close = false }
-- The route like in the game's own races instead of the pin on the map: a pink line along the whole race, a dot for every checkpoint, the next one marked in the world too.
-- The pin is taken away at the start and comes back when the race ends before the finish.
local Course = { at = {} :: { number }, n = 0, id = nil :: number?, column = nil :: number?, spot = nil :: any, told = 0, pin = false, line = false, owed = nil :: number?,
    arrows = nil :: any, whole = false, later = {} :: { [number]: number }, styles = {} :: { [string]: number }, -- whole: the line shows the whole race; later: icons of the checkpoints after the next
    own = nil :: any, px = 0.0, py = 0.0 } -- own: the race from the map you are in; px, py: your pin
function Course.unmark()
    if Course.column ~= nil then
        Shapes.drop(Course.column)
        Course.column = nil
    end
    if Course.id ~= nil then
        pcall(GameUI.remove_blip, Course.id)
        Course.id = nil
    end
end
function Course.unmark_later()
    for _, id in Course.later do
        pcall(GameUI.remove_blip, id)
    end
    table.clear(Course.later)
end
-- A pink dot for a checkpoint ("gate", bigger when it is the "next"), the race icon for the finish ("finish", "last" when it is the next). The next one is always on the
-- radar, the later ones on the map and, once near, on the radar.
function Course.style(kind: string): number?
    if Course.styles[kind] == nil then
        local dot = kind == "gate" or kind == "next"
        local ahead = kind == "next" or kind == "last"
        local sprite = vise.joaat("BLIP_ACTIVITY_RACING_STREET")
        if dot then
            local ok, id, why = pcall(GameUI.map.sprite, "road_rage_gate", { rgba = string.char(255, 102, 168, 255), width = 1, height = 1, shape = "circle", rim = 14, rim_color = 0x080808 })
            if not ok or id == nil then
                log("checkpoint icon: " .. tostring(if ok then why else id))
                return nil
            end
            sprite = id
        end
        local ok, id, why = pcall(GameUI.map.style, "road_rage_" .. kind, { parent = if ahead then 0x23D3CF94 else vise.joaat("BLIP_STYLE_SAFEHOUSE"), sprite = sprite,
            size = if kind == "gate" then 0.55 elseif kind == "next" then 0.8 else nil, sprite_color = if dot then nil else 0x080808, frame_color = 0xFF66A8 })
        if not ok or id == nil then
            log("checkpoint icon: " .. tostring(if ok then why else id))
            return nil
        end
        Course.styles[kind] = id
    end
    return Course.styles[kind]
end
function Course.mark_later()
    for i = Course.n + 1, #Course.at do
        local style = Course.style(if i == #Course.at then "finish" else "gate")
        if style == nil then
            return
        end
        local x, y, z = track_at(Course.at[i], 0)
        Course.later[i] = GameUI.blip({ coords = { x = x, y = y, z = z + 1 }, style = style })
    end
end
-- The whole race as one line. PATH::_START_SCRIPTED_GPS_ROUTE takes a target of several kinds; VISE offers the point and the blip, this is the list of points. The game
-- copies the list, draws it as it is, and by itself takes away what is behind you. Layout read from the code of 1.0.2.1.
-- A buffer stays where it is in memory, 8 bytes after the address that tostring gives; that is checked before anything is handed over.
function Course.draw(from: number, to: number): boolean
    local points = { { track_at(from, 0) } }
    local s = from
    while s < to do
        local ax, ay, az = track_at(s, 0)
        local far = math.min(s + 10, to)
        for reach = s + 20, math.min(s + 200, to), 10 do -- as far as a straight piece stays within a metre of the road
            local bx, by, bz = track_at(reach, 0)
            local l = math.max(math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2), 0.1)
            local off = false
            for q = s + 10, reach - 10, 10 do
                local x, y, z = track_at(q, 0)
                if math.abs((x - ax) * (by - ay) - (y - ay) * (bx - ax)) / l > 1 or math.abs(az + (bz - az) * (q - s) / (reach - s) - z) > 2 then
                    off = true
                    break
                end
            end
            if off then
                break
            end
            far = reach
        end
        s = far
        table.insert(points, { track_at(s, 0) })
    end
    local n = #points
    if n < 2 or n > 1000 then
        return false
    end
    local function where(b: buffer): number
        return (tonumber(string.match(tostring(b), "0x(%x+)") or "0", 16) or 0) + 8
    end
    local function point_to(b: buffer, o: number, to_what: number)
        buffer.writeu32(b, o, to_what % 4294967296)
        buffer.writeu32(b, o + 4, to_what // 4294967296)
    end
    local kind, list, goal_, params, cell = buffer.create(24), buffer.create(16 * n + 64), buffer.create(32), buffer.create(64), buffer.create(8)
    buffer.writeu32(kind, 16, 0x0A0410EC) -- the kind "list of points", 0x53F3CB590A0410EC
    buffer.writeu32(kind, 20, 0x53F3CB59)
    local o = (8 - where(list) % 16) % 16 -- the points must lie on 16 bytes
    buffer.writeu32(list, o + 8, n)
    buffer.writeu32(list, o + 16, 16)
    for i, p in points do
        for k = 1, 3 do
            buffer.writef32(list, o + 24 + 16 * i + 4 * (k - 1), p[k])
        end
    end
    point_to(goal_, 0, where(kind))
    point_to(goal_, 24, where(list) + o)
    point_to(cell, 0, where(params))
    for b, first in { [list] = { o + 8, n }, [kind] = { 16, 0x0A0410EC }, [goal_] = { 0, where(kind) % 4294967296 }, [cell] = { 0, where(params) % 4294967296 } } do
        local ok, seen = pcall(vise.memory.read, where(b) + first[1], 4)
        if not ok or buffer.readu32(seen, 0) ~= first[2] then
            log("no line for the whole race: a buffer is not where it should be")
            return false
        end
    end
    if not try("PATH::_INIT_SCRIPTED_GPS_ROUTE_PARAMS", "buf->", cell) or buffer.readu32(params, 28) ~= 0x333FC632 then -- the default colour, so the layout is the one we know
        log("no line for the whole race: unknown layout")
        return false
    end
    buffer.writeu32(params, 8, 2) -- slot
    buffer.writeu32(params, 28, 0x0490DEB3) -- pink
    point_to(params, 40, 0)
    point_to(params, 48, where(goal_))
    local ok, why = try("PATH::_START_SCRIPTED_GPS_ROUTE", "buf->", cell)
    if not ok then
        log("no line for the whole race: " .. tostring(why))
    end
    return ok
end
-- The next checkpoint. Without the line for the whole race, a line to this one.
function Course.lead()
    local x, y, z = track_at(Course.at[Course.n], 0)
    Course.spot = { x = x, y = y, z = z }
    if TUNE.route_line <= 0 or Course.whole then
        return
    end
    local ok, sent = try("VISE::_START_GPS_ROUTE", "i32,u32,u32,v3,h->i32", 2, 0x0490DEB3, 0, x, y, z, string.rep("\0", 16))
    Course.line = ok and sent == 1
    if not Course.line then
        log("no route line: " .. tostring(sent))
    end
end
-- Rows of arrows on the outside of the bends, like in the game's own street races.
Course.arrows = (function()
    local M = {}
    type Row = { mid: number, turn: number, out: { number }? }
    local rows: { Row } = {}
    local function take(r: Row)
        for _, id in r.out or {} do
            Shapes.drop(id)
        end
        r.out = nil
    end
    -- Every bend of at least TUNE.arrow_turn: where its middle is and how far it turns (left is more than 0).
    function M.begin(from: number, to: number)
        rows = {}
        local function turn(i: number): number
            local a, b, c = TRACK[i - 1], TRACK[i], TRACK[i + 1]
            return turn_between(math.atan2(c.y - b.y, c.x - b.x), math.atan2(b.y - a.y, b.x - a.x))
        end
        local i, last = math.max(math.floor(from / 10) + 2, 2), math.min(math.floor(to / 10), #TRACK - 1)
        while i <= last do
            local t = turn(i)
            if math.abs(t) < 0.05 then
                i += 1
                continue
            end
            local side = math.sign(t)
            local j, stop_at, sum, mid = i, i, 0.0, 0.0
            while j <= last and j - stop_at <= 2 do
                t = turn(j)
                if t * side >= 0.05 then
                    stop_at = j
                elseif t * side < -0.03 then
                    break
                end
                sum += t
                mid += t * (j - 1) * 10
                j += 1
            end
            if math.abs(sum) >= math.rad(TUNE.arrow_turn) then
                table.insert(rows, { mid = mid / sum, turn = sum, out = nil })
            end
            i = stop_at + 1
        end
    end
    -- Eight arrows, evenly along the outer edge of the bend.
    local function stand(r: Row): { number }
        local side = math.sign(r.turn) -- a left bend has its outside on the right
        local wide = 0.0
        for d = -20, 20, 10 do
            local _, _, _, _, half = track_at(r.mid + d, 0)
            wide += half / 5
        end
        local lat = side * (math.max(wide, 4) + 1.5)
        local edge = {}
        local along, middle = 0.0, 0.0
        for d = -40, 40, 2 do
            local ax, ay = track_at(r.mid + d - 8, 0)
            local bx, by = track_at(r.mid + d + 8, 0)
            local l = math.max(math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2), 0.1)
            local dx, dy = (bx - ax) / l, (by - ay) / l
            local x, y, z = track_at(r.mid + d, 0)
            x, y = x + dy * lat, y - dx * lat
            local e = edge[#edge]
            if e ~= nil then
                along += math.sqrt((x - e.x) ^ 2 + (y - e.y) ^ 2)
            end
            if d == 0 then
                middle = along
            end
            table.insert(edge, { x = x, y = y, z = z, dx = dx, dy = dy, at = along })
        end
        local list = {}
        local k = 1
        for n = 0, 7 do
            local want = middle + (n - 3.5) * TUNE.arrow_gap
            while k < #edge and edge[k].at < want do
                k += 1
            end
            local e, o = edge[k], edge[math.max(k - 1, 1)]
            local t = if e.at > o.at then math.clamp((want - o.at) / (e.at - o.at), 0, 1) else 0
            local x, y, z = o.x + (e.x - o.x) * t, o.y + (e.y - o.y) * t, o.z + (e.z - o.z) * t
            local gx, _, gz = probe(x, y, z + 3, x, y, z - 4)
            local id = Shapes.make(Shapes.ARROW, x, y, (if gx ~= nil then gz else z) + TUNE.arrow_up, math.pi / 2, math.atan2(e.dy, e.dx), TUNE.arrow_size, TUNE.arrow_size)
            if id ~= nil then
                table.insert(list, id)
            end
        end
        return list
    end
    function M.step()
        if #rows == 0 or TUNE.arrow_size <= 0 then
            return
        end
        for _, r in rows do
            if r.out == nil and here.s > r.mid - TUNE.arrow_far and here.s < r.mid + 45 and measured * 10 > math.min(r.mid + 30, TRACK_M - 30) then
                r.out = stand(r)
            elseif r.out ~= nil and (here.s > r.mid + 45 or here.s < r.mid - TUNE.arrow_far - 60) then
                take(r)
            end
        end
    end
    function M.clear()
        for _, r in rows do
            take(r)
        end
        rows = {}
    end
    return M
end)()
function Course.begin(from: number)
    Course.unmark_later()
    Course.arrows.clear()
    Course.at, Course.n, Course.told, Course.whole = {}, 1, 0, false
    if TUNE.checkpoints <= 0 then
        return
    end
    local finish = TRACK_M
    for i = math.floor(from / 10) + 2, #TRACK do -- the race is over 45 m from the pin, which can be before the line ends
        local p = TRACK[i]
        if (p.x - goal.x) ^ 2 + (p.y - goal.y) ^ 2 < 45 * 45 then
            finish = (i - 1) * 10
            break
        end
    end
    local count = math.max(math.floor((finish - from) / TUNE.checkpoints + 0.5), 1)
    local step = (finish - from) / count
    for i = 1, count - 1 do
        local s = from + step * i
        -- In the city: onto the tightest bend nearby, that is where you need to see it.
        local best, slowest = s, 40.0
        for d = -step * 0.25, step * 0.25, 10 do
            local p = TRACK[math.floor((s + d) / 10) + 1]
            if p ~= nil and p.fast < slowest then
                best, slowest = s + d, p.fast
            end
        end
        table.insert(Course.at, best)
    end
    table.insert(Course.at, finish)
    if marker() then
        Course.pin = true
        local _, px, py = try("MAP::_GET_WAYPOINT_COORDS", "->v3")
        Course.px, Course.py = px, py
        try("MAP::SET_WAYPOINT_OFF", "->")
    end
    if TUNE.route_line > 0 then
        Course.whole = Course.draw(from, finish)
        Course.line = Course.whole
    end
    Course.lead()
    Course.mark_later()
    Course.arrows.begin(from, finish)
end
function Course.step()
    local count = #Course.at
    if count == 0 then
        return
    end
    while Course.n < count and here.s > Course.at[Course.n] - 8 do
        Course.n += 1
        Course.unmark()
        if Course.later[Course.n] ~= nil then
            pcall(GameUI.remove_blip, Course.later[Course.n])
            Course.later[Course.n] = nil
        end
        Course.lead()
    end
    local show = Intro.left <= 0 and Intro.ending <= 0 and slow_until == nil and down_at == nil
    if not show then
        Course.unmark()
        return
    end
    if Course.told < Course.n - 1 then
        Course.told = Course.n - 1
        soft("GRAPHICS::_PLAY_ANIMPOSTFX_STACKHASH", "u32->", 0xD3CE8281) -- the short flash of the game's own races
        local text = string.format("Checkpoint %d / %d", Course.told, count)
        if not Board.say(string.upper(text), 1.8) then
            show_now("banner", text, nil, 1.5)
        end
    end
    if Course.id == nil and Course.column == nil then
        local x, y, z = track_at(Course.at[Course.n], 0)
        Course.column = Shapes.checkpoint(x, y, z, Course.n == count)
        if Course.column ~= nil then
            return
        end
        Course.id = GameUI.blip({ coords = { x = x, y = y, z = z + 2.5 }, style = Course.style(if Course.n == count then "last" else "next") or 0x23D3CF94 }) -- like the icon of the game's races
    end
end
function Course.close()
    Course.unmark()
    Course.unmark_later()
    Course.arrows.clear()
    Course.spot = nil
    Course.at = {}
    if Course.line then
        Course.line = false
        try("PATH::_STOP_ROUTE_IN_GPS_SLOT", "i32->", 2)
    end
    if Course.pin then
        Course.pin = false
        Course.owed = clock + 20 -- after WASTED the game drops a pin that is set too early, so it is tried for a while
    end
end
function Course.pin_back()
    if Course.owed == nil then
        return
    end
    if on or marker() or clock > Course.owed then
        Course.owed = nil
    elseif not dead(me()) and N("CAMERA::IS_SCREEN_FADED_IN", "->b") == true then
        try("HUD::_SET_NEW_WAYPOINT_AT_COORD", "f32,f32,f32,i32->", Course.px, Course.py, 0.0, 0)
    end
end

Closing.course = Course.close

-- The races on the map. Their lines come from the game's own GPS, taken once: x y z, only the points where the way bends.
type Race = { name: string, km: number, x: number, y: number, z: number, gx: number, gy: number, split: { string }?, line: string }
-- They are in lib/road_rage_routes.luau: one script may only be so long.
local RACES: { Race } = {}
local RACE_WORDS: { [string]: { number } } = {} -- where each name is in road_rage_races.png
do
    local ok, list = pcall(require, "road_rage_routes")
    if ok and type(list) == "table" and list.races ~= nil then
        RACES, RACE_WORDS = list.races, list.words
    else
        log("no races on the map: lib/road_rage_routes.luau is missing")
    end
end
function Races.points(race: Race): { { x: number, y: number, z: number } }
    local list = {}
    for _, p in string.split(race.line, ";") do
        local v = string.split(p, " ")
        table.insert(list, { x = tonumber(v[1]) :: number, y = tonumber(v[2]) :: number, z = tonumber(v[3]) :: number })
    end
    return list
end

-- Where the race begins: the first straight piece of the route.
local function start_spot(): number
    for s = 6, math.min(150, TRACK_M // 4), 6 do
        local slowest = 100.0
        for ahead = 0, 40, 10 do
            slowest = math.min(slowest, corner_v(s + ahead))
        end
        if slowest > 22 then
            return s
        end
    end
    return 6
end

-- again: the race you were just in, on the same route.
local function start(from: number?, race: Race?, again: boolean?)
    run += 1
    local mine = run
    Roam.leave()
    busy, on = true, true
    takedowns, taken_hits, crashes, your_wrecks = 0, 0, 0, 0
    Combo.at = -100
    back, slams, cleared = 0, 0, 0
    local ped = me()
    Racer.ped, Racer.god = ped, is_god(ped)
    environment(true)
    Races.clear()
    Banner.ready()
    try("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", ped, true)
    if not load_models(mine, { DRIVER, table.unpack(MODELS) }) then
        busy = false
        return
    end
    you = Roam.yours()
    busy = false
    if not alive(you) then
        say("Get in a car first")
        stop("no car")
        return
    end
    find_hidden()
    Racer.note(you :: string)
    prepare_car(you :: string)
    do
        local x, y, z = pos(you :: string)
        local _, gx, gy, gz = try("MAP::_GET_WAYPOINT_COORDS", "->v3")
        if not again then
            goal = { x = gx, y = gy, z = gz }
        end
        Course.own = race
        local line = if race ~= nil then Races.points(race) else nil
        if race ~= nil and line ~= nil then
            goal = line[#line]
            x, y, gx, gy = race.x, race.y, goal.x, goal.y
        end
        if again then
            x, y = Results.now.sx, Results.now.sy
        else
            Results.now = { sx = math.floor(x), sy = math.floor(y), gx = math.floor(gx), gy = math.floor(gy) }
        end
        local why: string? = nil
        if again then
        elseif line ~= nil then
            use_track(as_track(line))
            measured = 0
        else
            why = route_track()
        end
        if why == nil and TRACK_M < 400 then
            why = "too short"
        end
        if why ~= nil then
            log("no race: " .. why)
            say(if why == "too short" then "Set the marker farther away" else "No route to your marker")
            stop("no route")
            return
        end
        Results.counts = from == nil
        here = locate(x, y, nil)
        good_s = here.s
        busy = true
        fade_out()
        for _ = 1, 150 do -- moved to the start with the phone in hand, its controls could stay on the screen
            if not Racer.phone_out() then
                break
            end
            if not wait_frames(1, mine) then
                return
            end
        end
        if not jump(from or start_spot(), 14, mine) then
            return
        end
        busy = false
    end
    do
        local x, y, z = pos(you :: string)
        soft("MISC::CLEAR_AREA", "v3,f32,u64->", x, y, z, 300.0, "0x00000007FF7FDD37")
    end
    spawn_after = clock
    local way = Lives.promised or TRACK_M - here.s
    Goals.set(way)
    Lives.set(way)
    Board.from = here.s
    if TUNE.intro > 0 then
        title("Get ready", if race ~= nil then race.name else "", TUNE.intro)
    else
        title("Go!", "", 1)
    end
    Calls.reset()
    Course.begin(here.s)
    Board.open()
    Intro.begin()
    log("started")
end

-- The line ends on the road nearest to the marker, which can be a way off.
local function off_goal(x: number, y: number): boolean
    local e = TRACK[#TRACK]
    return (x - e.x) ^ 2 + (y - e.y) ^ 2 < 40 * 40
end

-- After the last life. True while the race only waits for the game.
local function dying(): boolean
    if Lives.dead_at ~= nil then
        if clock - Lives.dead_at > 5 or not dead(me()) then
            stop("wasted")
        end
        return true
    end
    if Lives.stage > 0 and dead(me()) then
        Lives.dead_at = clock
        log("wasted: " .. Goals.result())
        takedown_view_end()
        Board.close()
        down_at = nil
        return true
    end
    return false
end

-- The game shows its own health bar as soon as you are hurt. In a race only the lives count.
local function full_health()
    local ok, most = try("ENTITY::GET_ENTITY_MAX_HEALTH", "h,b->i32", me(), false)
    local ok2, now = try("ENTITY::GET_ENTITY_HEALTH", "h->i32", me())
    if ok and ok2 and now > 0 and now < most then
        try("ENTITY::SET_ENTITY_HEALTH", "h,i32,h,b,b->", me(), most, me(), false, false)
    end
end

local function tick(dt: number)
    if dying() then
        return
    end
    if not alive(you) then
        stop("your car is gone")
        return
    end
    local car = you :: string
    if Racer.cut() then
        return
    end
    if Lives.stage == 0 and N("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", car, -1) ~= me() then
        stop("you got out")
        return
    end
    if Lives.stage == 0 then -- also while you are wrecked: else the game says "Engine destroyed" and offers to tow the car
        try("VEHICLE::SET_VEHICLE_ENGINE_HEALTH", "h,f32->", car, 1.0)
        full_health()
    end
    if down_at == nil then
        soft("VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE", "h,f32->", car, TUNE.power) -- every frame: the game drops it after one
        handling(dt, car)
        steady(you :: string, here.s)
    end
    local x, y, z = pos(car)
    local vx, vy = vel(car)
    local v = math.sqrt(vx * vx + vy * vy)
    here = locate(x, y, here.s)
    your_v = v
    if Intro.ending > 0 then
        if Course.line then -- over the line: nothing left to lead to
            Course.line = false
            try("PATH::_STOP_ROUTE_IN_GPS_SLOT", "i32->", 2)
        end
        local pick = Intro.end_step(dt)
        if pick == 2 then
            table.insert(pending, { restart = true })
        elseif pick ~= nil then
            stop("finished")
        end
        return
    end
    Intro.step(dt)
    if Intro.left <= 0 then
        Board.step(dt, takedowns, Goals.next())
    end
    if Intro.left > 0 or (cam ~= nil and down_at == nil) then
        -- Nobody can steer while the camera is elsewhere: the car keeps its lane by itself.
        local _, wheels = try("VEHICLE::IS_VEHICLE_ON_ALL_WHEELS", "h->b", car)
        if wheels == true then
            hold_line(car, here, if Intro.left > 0 then 24 else math.max(v, 18), here.lat, dt)
        end
    end
    if down_at == nil and v > 8 and math.abs(here.lat) < here.half and math.abs(z - here.z) < 3 then
        good_s = here.s
    end
    if (x - goal.x) ^ 2 + (y - goal.y) ^ 2 < 45 * 45 or (here.s > TRACK_M - 25 and off_goal(x, y)) then
        Course.pin = Course.pin and Course.own ~= nil -- arrived: it stays away, unless it was for somewhere else
        if not Intro.finish() then
            say(Goals.result())
            stop("arrived")
        end
        return
    end
    measure()
    Course.step()
    recover(dt, x, y, z, v)
    if down_at == nil and your_hp < TUNE.your_hp * 0.7 then
        Broken.show(car, if your_hp < TUNE.your_hp * 0.4 then 2 else 1, if math.random() < 0.5 then 1 else 0)
    end
    if Lives.over then
        Lives.over = false
        if not Intro.finish(true) then
            say("Out of lives")
            stop("out of lives")
        end
        return
    end
    Calls.step(dt, car, down_at == nil and clock > safe_until and clock - touch_at > 1)
    Traffic.open = Intro.left <= 0 and Intro.ending <= 0
    Slow.step(dt, v)
    sweep(dt, x, y, z)
    line_up()
    local attackers = if Intro.left > 0 or clock < Respawn.quiet then 99 else 0
    for _, r in rivals do
        if r.mode == "ram" or r.mode == "pit" then
            attackers += 1
        end
    end
    for _, r in table.clone(rivals) do
        if not alive(r.car) or not alive(r.ped) then
            table.remove(rivals, table.find(rivals, r) :: number)
            let_go(r)
        else
            attackers = drive_rival(r, dt, x, y, z, vx, vy, if After.on and down_at ~= nil then math.max(v, After.v) else v, attackers) -- they drive on past your wreck
            if r.hp < 78 and table.find(rivals, r) ~= nil then
                Broken.show(r.car, if r.hp < 48 then 2 else 1, here.lat - r.lat) -- on the side you came from
            end
        end
    end
    drive_wrecks()
    if #rivals < TUNE.pack and clock > spawn_after and (v > 8 or Slow.risk > 0) and here.s < TRACK_M - 180 then
        spawn_after = clock + (if add_rival() then 0.4 else 0.2)
    end

    if (no_help == nil and tell_t == 0) or (x - no_help_at.x) ^ 2 + (y - no_help_at.y) ^ 2 > 700 * 700 then
        no_emergency(true)
    end
    View.step()
    if (clock < Look.till and cam == nil or cam_on ~= nil) and down_at == nil then -- also during a takedown shot, so it is in place when the picture comes back
        soft("CAMERA::_RESET_GAMEPLAY_CAM_HEADING_AND_PITCH", "->")
    end
    if slow_until ~= nil and clock > slow_until then
        if down_at ~= nil then -- your own wreck: the camera stays on it until the screen is black
            slow_until = nil
            time_scale(1.0)
        else
            takedown_view_end()
        end
    end
    if down_at ~= nil and (Respawn.at == nil or not Respawn.placed) then
        Front.step(car)
        After.step(dt, car)
    end
    Banner.timer = if After.on and down_at ~= nil and Respawn.at == nil and After.n < TUNE.after_most
        then math.clamp((down_at + TUNE.down_s - clock) / (TUNE.down_s + TUNE.after_s), 0, 1) else nil

    tell_t += dt
    if tell_t > 3 then
        tell_t = 0
    end

end

-- The dark bar along the top on takedowns and your own wrecks. Banner draws it, with the words on it.
local WHEEL = vise.joaat("INPUT_OPEN_WHEEL_MENU")
local Screen = { wheel = 0.0 }
-- Our pictures lie above the game's display, but under its wheel menu: the game draws both on one level and fades the display out for the wheel.
function Screen.under(dt: number)
    local _, held = soft("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, WHEEL)
    Screen.wheel = if held == true then 0.35 else math.max(Screen.wheel - dt, 0) -- it takes a moment to fade away
    if Screen.wheel > 0 then
        soft("GRAPHICS::SET_SCRIPT_GFX_DRAW_ORDER", "i32->", 2)
    end
end
function Screen.over()
    if Screen.wheel > 0 then
        soft("GRAPHICS::SET_SCRIPT_GFX_DRAW_ORDER", "i32->", 4) -- all scripts share it; 4 is the game's own
    end
end
function Screen.step(dt: number)
    local want = if on and not busy and (slow_until ~= nil or down_at ~= nil or Banner.in_bar()) then 1 else 0
    Banner.level += math.clamp(want - Banner.level, -4 * dt, 5 * dt)
end

-- Sparks where metal meets metal: streaks of light that fly on with the car and fall, and a flash on the road.
local Sparks = (function()
    local M = {}
    local MOST = 80
    local list: { any } = {}
    local pic: any = nil
    local flash = { x = 0.0, y = 0.0, z = 0.0, power = 0.0 }
    local bx, by = buffer.create(4), buffer.create(4)
    function M.burst(x: number, y: number, z: number, vx: number, vy: number, count: number, wild: number)
        count = math.floor(count * TUNE.sparks + math.random())
        if count <= 0 or TUNE.sparks <= 0 then
            return
        end
        for _ = 1, count do
            if #list >= MOST then
                table.remove(list, 1)
            end
            local a = math.random() * 2 * math.pi
            local out = wild * (0.3 + math.random())
            local keep = 0.35 + 0.5 * math.random()
            table.insert(list, { x = x, y = y, z = z, vx = vx * keep + math.cos(a) * out, vy = vy * keep + math.sin(a) * out,
                vz = 0.5 + math.random() * wild * 0.9, age = 0.0, life = 0.2 + math.random() * 0.4, floor = z - 0.45 })
        end
        flash.x, flash.y, flash.z, flash.power = x, y, z, math.min(flash.power + count * 0.5, 6)
    end
    local function spot(x: number, y: number, z: number): (number?, number)
        local ok, seen = pcall(N, "GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b", x, y, z, bx, by)
        if not ok or seen ~= true then
            return nil, 0
        end
        return buffer.readf32(bx, 0), buffer.readf32(by, 0)
    end
    function M.clear()
        table.clear(list)
        flash.power = 0
    end
    function M.step(dt: number)
        if flash.power > 0.2 then
            soft("GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->", flash.x, flash.y, flash.z + 0.2, 255, 150, 60, 7.0, flash.power * (0.6 + 0.4 * math.random()))
            flash.power *= math.max(1 - 9 * dt, 0)
        end
        if #list == 0 then
            return
        end
        if pic == nil then
            local ok, key = Held.load("road_rage/road_rage_spark.png", "road_rage_spark")
            pic = if ok and type(key) == "string" then key else false
        end
        if pic == false then
            M.clear()
            return
        end
        dt = math.min(dt, 0.05) * (if View.on then View.scale elseif slow_until ~= nil then TUNE.down_slow else 1)
        local vw, vh = vise.ui.viewport_size()
        local hash = vise.joaat("road_rage_spark")
        for i = #list, 1, -1 do
            local p = list[i]
            p.age += dt
            if p.age > p.life then
                table.remove(list, i)
            else
                p.vz -= 9.8 * dt
                p.x += p.vx * dt
                p.y += p.vy * dt
                p.z += p.vz * dt
                if p.z < p.floor and p.vz < 0 then
                    p.z, p.vz = p.floor, -p.vz * 0.4
                end
                local x1, y1 = spot(p.x, p.y, p.z)
                local x2, y2 = spot(p.x - p.vx * 0.012, p.y - p.vy * 0.012, p.z - p.vz * 0.03)
                if x1 ~= nil and x2 ~= nil then
                    local ex, ey = (x1 - x2) * vw, (y1 - y2) * vh
                    local long = math.clamp(math.sqrt(ex * ex + ey * ey), vh * 0.006, vh * 0.07)
                    local left = 1 - p.age / p.life
                    local shape, flat = vw / vh, math.sqrt(ex * ex + ey * ey) + 0.001 -- the game turns pictures as if the screen were square
                    long *= math.sqrt(ex * ex + shape * shape * ey * ey) / flat
                    -- white-hot, then yellow, then orange
                    pcall(N, "GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV", "u64,u32,f32,f32,f32,f32,f32,i32,i32,i32,i32,f32,f32,f32,f32->", pic, hash,
                        (x1 + x2) / 2, (y1 + y2) / 2, long / vw, 0.0042, -math.atan2(shape * ey, ex), 255, math.floor(130 + 115 * left), math.floor(40 + 170 * left * left),
                        math.floor(255 * math.min(left * 2, 1)), 0.0, 0.0, 1.0, 1.0)
                end
            end
        end
    end
    -- A car that is touching something: from the side where the other car or the railing is.
    function M.scrape(car: string, at: At, dt: number, dx: number, dy: number)
        local vx, vy = vel(car)
        local v = math.sqrt(vx * vx + vy * vy)
        if v < 7 then
            return
        end
        local x, y, z = pos(car)
        local ahead = (math.random() - 0.4) * 3
        M.burst(x + dx * 1.05 + at.dx * ahead, y + dy * 1.05 + at.dy * ahead, z + 0.05 + math.random() * 0.3, vx, vy, math.min(v, 50) * 1.6 * dt, 3.5)
    end
    -- Every frame in a race: your car and the rivals near you.
    function M.look(dt: number)
        if TUNE.sparks <= 0 then
            return
        end
        local x, y = pos(you :: string)
        for i = 0, #rivals do
            local car = if i == 0 then you :: string else rivals[i].car
            local at = if i == 0 then here else { s = rivals[i].s, lat = rivals[i].lat, dx = here.dx, dy = here.dy, half = here.half }
            if i == 0 or math.abs(at.s - here.s) < 70 then
                local ok, now = try("ENTITY::HAS_ENTITY_COLLIDED_WITH_ANYTHING", "h->b", car)
                if ok and now == true then
                    local mate = if i == 0 then nil else rivals[i]
                    if i == 0 then
                        for _, r in rivals do
                            mate = if r.touching then r else mate
                        end
                    elseif not rivals[i].touching then
                        mate = nil
                    end
                    if mate ~= nil then
                        if i == 0 then -- once for both cars
                            local ox, oy = pos(mate.car)
                            local l = math.max(math.sqrt((ox - x) ^ 2 + (oy - y) ^ 2), 0.1)
                            M.scrape(car, at, dt, (ox - x) / l, (oy - y) / l)
                        end
                    elseif at.half - math.abs(at.lat) < 3 then
                        local side = if at.lat > 0 then 1 else -1
                        M.scrape(car, at, dt, at.dy * side, -at.dx * side)
                    end
                end
            end
        end
    end
    -- A hard hit between you and another car.
    function M.hit(car: string, speed: number)
        local x, y, z = pos(you :: string)
        local ox, oy, oz = pos(car)
        local vx, vy = vel(car)
        M.burst((x + ox) / 2, (y + oy) / 2, (z + oz) / 2 + 0.2, vx, vy, math.clamp(speed * 3, 8, 40), 3 + math.min(speed, 20) * 0.3)
    end
    return M
end)()
Closing.sparks = Sparks.clear
Calls.sparks = Sparks.hit

-- The pink dot at the next checkpoint, only if the game's own column can't be made. Drawn, because the game shows its own markers only within about 100 m; same look as those.
-- (A drawn cylinder like in the game's races was tried: it lies over signs and poles.)
local Dot = (function()
    local M = {}
    local at: { x: number, y: number, a: number }? = nil
    local bx, by = buffer.create(4), buffer.create(4)
    function M.step()
        at = nil
        local p = if on and Course.column == nil and Screen.wheel <= 0 then Course.spot else nil
        if p == nil or TUNE.dot <= 0 or busy or Board.phone or Intro.left > 0 or Intro.ending > 0 or slow_until ~= nil or down_at ~= nil
            or fading or N("CAMERA::IS_SCREEN_FADED_IN", "->b") ~= true then
            return
        end
        local cx, cy = N("CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
        local d = math.sqrt((p.x - cx) ^ 2 + (p.y - cy) ^ 2)
        local a = math.clamp((d - 10) / 10, 0, 1) * math.clamp((TUNE.dot - d) / 60, 0, 1)
        local ok, seen = try("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b", p.x, p.y, p.z + 3, bx, by)
        if a > 0.01 and ok and seen == true then
            at = { x = buffer.readf32(bx, 0), y = buffer.readf32(by, 0), a = a }
        end
    end
    vise.ui.on_hud(function()
        local q = at
        if q ~= nil then
            local w, h = vise.ui.viewport_size()
            local r = h * 0.009
            local x, y = q.x * w, q.y * h
            vise.ui.draw_rect(x - r - 1.5, y - r - 1.5, r * 2 + 3, r * 2 + 3, 0.1, 0.02, 0.06, 0.55 * q.a, r + 1.5)
            vise.ui.draw_rect(x - r, y - r, r * 2, r * 2, 1.0, 0.4, 0.66, q.a, r)
        end
    end)
    return M
end)()

-- The game's mission marker on every rival. On a car it is refused for traffic, so when that fails it is a marker on a spot that
-- moves along with the car.
Marks = (function()
    local M = {}
    local OBJECTIVE = 0x1857A152 -- blip_style_objective
    local white: number? = nil
    local marks: { [any]: { id: number, on_car: boolean } } = {}
    local function drop(r: any)
        pcall(GameUI.remove_blip, marks[r].id)
        marks[r] = nil
    end
    function M.clear()
        for r in marks do
            drop(r)
        end
    end
    function M.step()
        local show = TUNE.markers == 1 and on and not busy and Intro.left <= 0 and Intro.ending <= 0 and slow_until == nil and down_at == nil
        for r in marks do
            if not show or table.find(rivals, r) == nil or not alive(r.car) then
                drop(r)
            end
        end
        if not show then
            return
        end
        if white == nil then -- the game's races show rivals in white
            local ok, style = pcall(GameUI.map.style, "road_rage_rival", { parent = OBJECTIVE, sprite_color = 0xFFFFFF, frame_color = 0xFFFFFF })
            white = if ok and style ~= nil then style else OBJECTIVE
        end
        for _, r in rivals do
            if alive(r.car) then
                local x, y, z = pos(r.car)
                local vx, vy, vz = vel(r.car)
                x, y, z = x + vx / 30, y + vy / 30, z + 1.7 + vz / 30 -- where it is when the picture is drawn
                local m = marks[r]
                if m == nil then
                    local id = GameUI.blip({ entity = r.car, style = white })
                    local on_car = id ~= nil
                    if id == nil then
                        id = GameUI.blip({ coords = { x = x, y = y, z = z }, style = white })
                    end
                    if id ~= nil then
                        m = { id = id, on_car = on_car }
                        marks[r] = m
                    end
                elseif not m.on_car then
                    try("MAP::SET_BLIP_COORDS", "i32,v3->b", m.id, x, y, z)
                end
            end
        end
    end
    return M
end)()

-- Race starts: an icon on the map and over the road, and when you stop there a notice. Gas and brake together start it.
-- After loading another save the icons may be gone and their numbers belong to other markers: those are left alone.
function Races.ours(i: number): boolean
    local ok, x, y = try("MAP::GET_BLIP_COORDS", "i32->v3", Races.icons[i])
    return ok and math.abs(x - RACES[i].x) < 2 and math.abs(y - RACES[i].y) < 2
end
function Races.drop(i: number)
    if Races.icons[i] ~= nil and Races.ours(i) then
        pcall(GameUI.remove_blip, Races.icons[i])
    end
    Races.icons[i] = nil
end
function Races.clear()
    for i in RACES do
        Races.drop(i)
    end
    table.clear(Races.icons)
    Races.shown, Races.pinned = false, nil
    Races.near, Races.held = nil, 0
end
-- Own category "Road Rage" in the big map's filters. The icons are children of the game's Activities style itself (0xC277C3A0; a child of one of its children isn't
-- shown at all): small dots on the map that open up when you zoom in. Such icons are only on the radar close by (the nearest race gets the modifier that keeps it at
-- the edge) and not known to show over the road. So a race you are at has a child of the mission style, which does.
function Races.style(here_now: boolean): number
    local made = Races.made[here_now]
    if made == nil then
        if Races.row == nil then
            local ok, id, why = pcall(GameUI.map.row, "road_rage", { label = "Road Rage", image = "road_rage/road_rage_map.png", glyph = true })
            if not ok or id == nil then
                log("map category: " .. tostring(if ok then why else id))
            end
            Races.row = if ok and id ~= nil then id else 0
        end
        local parent = if here_now then 0x1857A152 else 0xC277C3A0
        local ok, id, why = pcall(GameUI.map.style, if here_now then "road_rage_near" else "road_rage_race", { parent = parent, sprite = vise.joaat("BLIP_ACTIVITY_RACING_STREET"),
            category = if Races.row ~= 0 then Races.row else nil })
        if not ok or id == nil then
            log("race icon: " .. tostring(if ok then why else id))
        end
        made = if ok and id ~= nil then id else parent
        Races.made[here_now] = made
    end
    return made
end
function Races.icon(i: number, near: boolean)
    Races.drop(i)
    local race = RACES[i]
    local here_now = near and Races.close
    local id, why = GameUI.blip({ coords = { x = race.x, y = race.y, z = race.z + 1 }, style = Races.style(here_now), text = race.name })
    if id == nil then
        log("no icon for " .. race.name .. ": " .. tostring(why))
    else
        soft("MAP::BLIP_ADD_MODIFIER", "i32,u32->b", id, 0x369088DE) -- the game's own black on pink: with colours in the style the map's list shows it white
    end
    if id ~= nil and not here_now then
        soft("MAP::BLIP_ADD_MODIFIER", "i32,u32->b", id, 0x14913567) -- ZOOM_0: from which zoom the dot opens up
        if near then
            soft("MAP::BLIP_ADD_MODIFIER", "i32,u32->b", id, vise.joaat("BLIP_MODIFIER_RADAR_EDGE_ALWAYS"))
        end
    end
    Races.icons[i] = id
end
function Races.show()
    local x, y = pos(me())
    local best, far = nil, math.huge
    for i, race in RACES do
        local d = (race.x - x) ^ 2 + (race.y - y) ^ 2 
        if i == Races.pinned then
            d *= 0.8 -- so two starts equally far away don't take turns
        end
        if d < far then
            best, far = i, d
        end
    end
    local race = if best ~= nil then RACES[best] else nil
    if race == nil then
        return
    end
    local close = (race.x - x) ^ 2 + (race.y - y) ^ 2 < (if Races.close then 180 else 150) ^ 2
    if Races.shown and best == Races.pinned and close == Races.close then
        return
    end
    Races.close = close
    for i in RACES do
        if not Races.shown or i == best or i == Races.pinned then
            Races.icon(i, i == best)
        end
    end
    Races.shown, Races.pinned = true, best
end
function Races.tell(race: Race)
    local aims = Goals.count_for(race.km * 1000)
    local best = Results.find({ sx = race.x, sy = race.y, gx = race.gx, gy = race.gy })
    local text = string.format("%s, %.1f km. Takedowns: %d bronze, %d silver, %d gold.", race.name, race.km, aims[1], aims[2], aims[3])
    if best ~= nil then
        local medal = ({ "bronze", "silver", "gold" })[best.medal]
        text ..= string.format(" Your best: %d%s.", best.downs, if medal ~= nil then ", " .. medal else "")
    end
    show_now("tip", "Road Rage", text .. " Hold gas and brake to start.", 7)
end
function Races.step(dt: number)
    Races.look_in -= dt
    if Races.look_in <= 0 then
        Races.look_in = 0.25
        Roam.look()
        if Roam.why ~= nil then
            if Races.shown then
                Races.clear()
            end
            return
        end
        Races.show()
        Races.check_in -= 0.25
        if Races.check_in <= 0 then
            Races.check_in = 2
            local lost = 0
            for i in RACES do
                if Races.icons[i] ~= nil and not Races.ours(i) then
                    lost += 1
                    Races.icon(i, i == Races.pinned)
                end
            end
            if lost > 0 then
                log(lost .. " race icons were gone, put back")
            end
        end
        local x, y, z = pos(me())
        local best, far = nil, 260.0
        for i, race in RACES do
            local d = math.sqrt((race.x - x) ^ 2 + (race.y - y) ^ 2)
            if d < far and math.abs(race.z - z) < 12 then
                best, far = i, d
            end
        end
        Races.near = if best ~= nil and far < TUNE.race_near then best else nil
        if best == nil or far > 60 then
            Races.told = nil
        end
        if Races.near ~= nil and Roam.yours() == nil then
            Races.near = nil -- on foot
        end
    end
    local i = Races.near
    if i == nil or Roam.why ~= nil then
        Races.held, Races.armed = 0, false
        return
    end
    local vx, vy = vel(me())
    local v = math.sqrt(vx * vx + vy * vy)
    if Races.told ~= i and v < 6 then
        Races.told = i
        Races.tell(RACES[i])
    end
    local _, gas = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, GAS_PEDAL)
    local _, brake = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, BRAKE_PEDAL)
    local both = type(gas) == "number" and type(brake) == "number" and gas > 0.5 and brake > 0.5
    if not both then
        Races.armed = true -- both let go once: not from the braking you came in with, or the race before
        Races.held = 0
    elseif Races.armed and v < 6 then
        Races.held += dt
        soft("PAD::SET_CONTROL_SHAKE", "i32,i32,i32->", 0, 60, math.floor(40 + 120 * math.min(Races.held / TUNE.race_hold, 1)))
        if Races.held >= TUNE.race_hold then
            Races.held, Races.armed = 0, false
            Lives.promised = nil
            table.insert(pending, { start = true, race = i })
        end
    end
end


local App: any = nil
local function command(p: any)
    if p.stop then
        if p.cancel and on then
            local mine = run
            busy = true
            fade_out()
            if wait_frames(25, mine) then
                stop("cancelled")
                say("Event cancelled")
            end
        else
            stop("asked")
        end
    end
    if p.restart and on and Lives.stage == 0 and TRACK_M >= 400 then
        local race = Course.own
        local pin = Course.pin or race == nil -- your marker comes back when this one is called off
        local mine = run
        busy = true
        fade_out()
        if wait_frames(25, mine) then
            stop("again")
            start(nil, race, true)
            if on and pin and not marker() then
                Course.pin = true
            end
        end
    end
    if p.start then
        if on then
            stop("called off")
        end
        Lives.promised = if type(p.metres) == "number" then p.metres else nil
        Roam.look() -- also here: something can have begun since you pressed the button
        if Roam.why ~= nil then
            say(Roam.why)
            return
        end
        if Roam.yours() == nil then
            say("Get in a car first") -- also as a passenger, on a bike or in a boat
            return
        end
        start(if type(p.at) == "number" then p.at else nil, if type(p.race) == "number" then RACES[p.race] else nil)
    end
end

----------------------------------------------------------------------------
-- "Road Rage" on the phone: shows the way to the marker on your map; Begin starts the race there.
-- How the screen gets onto the phone, and the letter pictures, come from OberDriver (c) 2026 armaku, MIT licence;
-- the letters are Inter, SIL Open Font License. Both licences are in road_rage/.
----------------------------------------------------------------------------

App = (function()
    local M = {}
    local now = 0.0 -- its own clock: the main one stands still while a race is set up
    local NAME = "Road Rage"
    type Place = { x: number, y: number, z: number }
    local function player(): string
        return me()
    end
    local function exists(e: string?): boolean
        return alive(e)
    end
    -- Drawing on the phone, in its pixels (690 x 1206, y down) --------------------------------------------------------
    local W, H = 690, 1206
    local WARM = 3 -- frames drawn before it goes on the phone; an empty one shows the lock screen
    type Colour = { number }
    local pics: { [string]: { key: string, hash: number } } = {}
    local loaded = false
    local target, target_was, linked, drawn = -1, -1, false, 0
    local phone: string? = nil

    local FACES: { [string]: { px: number, ascent: number, glyphs: { [number]: { number } } } } = require("road_rage_letters")

    local function load_pictures()
        if loaded or vise.gameui.picture_load == nil then
            return
        end
        loaded = true
        for _, name in { "px", "round", "glyphs", "sheet2", "emblem", "races" } do
            local id = "road_rage_" .. name
            local ok, key, why = Held.load("road_rage/" .. id .. ".png", id)
            if ok and key then
                pics[name] = { key = tostring(key), hash = vise.joaat(id) }
            else
                log("picture " .. id .. " not loaded: " .. tostring(if ok then why else key))
            end
        end
    end

    local function phone_in_hand(ped: string): string?
        local ok, model = try("MOBILE::_GET_MOBILE_PHONE_MODEL_FOR_PED", "h->u32", ped)
        if ok then
            for _, hand in { "ENTITY::_GET_ENTITY_ATTACHED_TO_PED_RIGHT_HAND", "ENTITY::_GET_ENTITY_ATTACHED_TO_PED_LEFT_HAND" } do
                local there, e = try(hand, "h->h", ped)
                if there and e ~= nil and vise.native.handle_valid(e) then
                    local fine, m = try("ENTITY::GET_ENTITY_MODEL", "h->u32", e)
                    if fine and m == model then
                        return e
                    end
                end
            end
        end
        return nil
    end

    local function detach()
        if target >= 0 then
            if linked and phone ~= nil and target_was >= 0 and exists(phone) then
                try("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", phone, 0, target_was)
            end
            try("GRAPHICS::_DEALLOCATE_RENDER_TARGET", "i32->", target)
        end
        target, target_was, phone, linked, drawn = -1, -1, nil, false, 0
    end

    local function frame(paint: () -> ())
        local p = if pics.px ~= nil and pics.glyphs ~= nil then phone_in_hand(player()) else nil
        if p == nil or (phone ~= nil and p ~= phone) then
            detach()
        end
        if p == nil then
            return
        end
        if target < 0 then
            local ok, id = try("GRAPHICS::_ALLOCATE_RENDER_TARGET", "i32,i32,i32,b->i32", W, H, 28, false)
            if not ok or type(id) ~= "number" or id < 0 then
                return
            end
            target, phone = id, p
            local fine, was = try("HUD::_GET_ENTITY_RENDER_TARGET_ID", "h,i32->i32", p, 0)
            target_was = if fine and type(was) == "number" then was else -1
        end
        try("HUD::SET_TEXT_RENDER_ID", "i32->", target)
        local ok, why = pcall(paint)
        try("HUD::SET_TEXT_RENDER_ID", "i32->", 0)
        if not ok then
            log("phone screen: " .. tostring(why))
            detach()
            return
        end
        drawn += 1
        if not linked and drawn >= WARM then
            try("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", phone, 0, target)
            linked = true
        end
    end

    local function sprite(name: string, x: number, y: number, w: number, h: number, c: Colour, a: number, u1: number, v1: number,
        u2: number, v2: number)
        local p = pics[name]
        if p ~= nil then
            N("GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV", "u64,u32,f32,f32,f32,f32,f32,i32,i32,i32,i32,f32,f32,f32,f32->", p.key, p.hash,
                (x + w / 2) / W, (y + h / 2) / H, w / W, h / H, 0, c[1], c[2], c[3], math.floor(a * 255 + 0.5), u1, v1, u2, v2)
        end
    end
    local function rect(x: number, y: number, w: number, h: number, c: Colour)
        sprite("px", x, y, w, h, c, 1, 0.25, 0.25, 0.75, 0.75)
    end
    -- The phone draws only so many pictures a frame; letter by letter the lower half of the screen went missing. So whole lines
    -- and boxes come from one sheet, and only the numbers are put together from letters.
    local SHEET_W, SHEET_H = 2048, 536
    local BAKED: { [string]: { number } } = {
        ["295x146r28"] = { 2, 2, 295, 146 },
        ["190x146r28"] = { 301, 2, 190, 146 },
        ["610x100r28"] = { 495, 2, 610, 100 },
        ["610x104r28"] = { 1109, 2, 610, 104 },
        ["610x104r52"] = { 2, 152, 610, 104 },
        ["bold|Road Rage"] = { 616, 152, 306, 73, 298 },
        ["bold|Begin"] = { 926, 152, 167, 73, 159 },
        ["bold|Cancel event"] = { 1097, 152, 373, 62, 365 },
        ["semibold|Race is on"] = { 1474, 152, 285, 62, 277 },
        ["semibold|Your marker"] = { 2, 260, 342, 62, 334 },
        ["semibold|No destination"] = { 348, 260, 401, 62, 393 },
        ["regular|Pedal to the medal and meddle on the metal!"] = { 753, 260, 849, 41, 841 },
        ["regular|The event follows the selected GPS route."] = { 2, 326, 803, 41, 795 },
        ["regular|If you stray from it, you'll be reset on the route."] = { 809, 326, 895, 49, 887 },
        ["regular|Takedown targets"] = { 2, 379, 350, 49, 342 },
        ["regular|Bronze"] = { 356, 379, 142, 41, 134 },
        ["regular|Silver"] = { 502, 379, 114, 41, 106 },
        ["regular|Gold"] = { 620, 379, 97, 41, 89 },
        ["regular|No medal"] = { 721, 379, 188, 41, 180 },
        ["regular|Your lives"] = { 913, 379, 195, 41, 187 },
        ["regular|Lives"] = { 1112, 379, 107, 41, 99 },
        ["regular|Takedowns"] = { 1223, 379, 228, 41, 220 },
        ["regular|takedowns"] = { 1455, 379, 215, 41, 207 },
        ["regular|To go"] = { 1674, 379, 118, 49, 110 },
        ["regular|Progress"] = { 1796, 379, 178, 49, 170 },
        ["regular|Your best on this route"] = { 2, 432, 439, 41, 431 },
        ["regular|Not finished yet"] = { 445, 432, 307, 49, 299 },
        ["regular|All your races"] = { 756, 432, 267, 49, 259 },
        ["regular|finished"] = { 1027, 432, 160, 41, 152 },
        ["medium|Get in a car first"] = { 1191, 432, 314, 41, 306 },
        ["medium|Set a marker on your map first"] = { 2, 485, 590, 49, 582 },
        ["medium|Looking for a route..."] = { 596, 485, 407, 49, 399 },
        ["medium|Set the marker farther away"] = { 1007, 485, 545, 49, 537 },
    }
    local function box(x: number, y: number, w: number, h: number, r: number, c: Colour)
        local b = BAKED[w .. "x" .. h .. "r" .. r]
        if b ~= nil and pics.sheet2 ~= nil then
            sprite("sheet2", x, y, w, h, c, 1, b[1] / SHEET_W, b[2] / SHEET_H, (b[1] + b[3]) / SHEET_W, (b[2] + b[4]) / SHEET_H)
            return
        end
        rect(x + r, y, w - 2 * r, h, c)
        rect(x, y + r, r, h - 2 * r, c)
        rect(x + w - r, y + r, r, h - 2 * r, c)
        sprite("round", x, y, r, r, c, 1, 0, 0, 0.5, 0.5)
        sprite("round", x + w - r, y, r, r, c, 1, 0.5, 0, 1, 0.5)
        sprite("round", x, y + h - r, r, r, c, 1, 0, 0.5, 0.5, 1)
        sprite("round", x + w - r, y + h - r, r, r, c, 1, 0.5, 0.5, 1, 1)
    end
    local function width(s: string, face: string, size: number): number
        local f, w = FACES[face], 0
        for i = 1, #s do
            local g = f.glyphs[string.byte(s, i)]
            w += if g ~= nil then g[7] else 0
        end
        return w * size / f.px
    end
    -- One line of text around the height `cy`; shrinks to fit `room`.
    local function words(x: number, cy: number, s: string, face: string, size: number, c: Colour, align: string?, room: number?)
        local f = FACES[face]
        local b, from, sw, sh = BAKED[face .. "|" .. s], "sheet2", SHEET_W, SHEET_H
        if b == nil then
            b, from, sw, sh = RACE_WORDS[face .. "|" .. s], "races", 2048, 2048
        end
        if b ~= nil and pics[from] ~= nil then
            local k = size / f.px
            if room ~= nil and b[5] * k > room then
                k = room / b[5]
            end
            local wide = b[5] * k
            local left = if align == "right" then x - wide elseif align == "center" then x - wide / 2 else x
            sprite(from, left - 4 * k, cy + f.px * k * 0.727 / 2 - f.ascent * k, b[3] * k, b[4] * k, c, 1, b[1] / sw, b[2] / sh,
                (b[1] + b[3]) / sw, (b[2] + b[4]) / sh)
            return
        end
        local w = width(s, face, size)
        if room ~= nil and w > room then
            size *= room / w
            w = room
        end
        local k = size / f.px
        local pen = if align == "right" then x - w elseif align == "center" then x - w / 2 else x
        local top = cy + size * 0.727 / 2 - f.ascent * k
        for i = 1, #s do
            local g = f.glyphs[string.byte(s, i)]
            if g ~= nil then
                if g[3] > 0 then
                    sprite("glyphs", pen + g[5] * k, top + g[6] * k, g[3] * k, g[4] * k, c, 1, g[1] / 2048, g[2] / 920,
                        (g[1] + g[3]) / 2048, (g[2] + g[4]) / 920)
                end
                pen += g[7] * k
            end
        end
    end

    -- The screen. The phone shows colours far brighter than they are written here.
    local BG, CARD, WHITE, GREY = { 1, 2, 2 }, { 3, 6, 6 }, { 225, 225, 225 }, { 110, 118, 118 }
    local MEDALS = { { "Bronze", { 120, 52, 14 } }, { "Silver", { 120, 128, 132 } }, { "Gold", { 190, 120, 8 } } }
    local ORANGE, OFF, OFF_INK = { 235, 62, 18 }, { 8, 10, 10 }, { 60, 64, 64 }
    local INK = { 6, 2, 1 } -- on orange
    local LEFT, RIGHT = 40, 650
    local has_marker = false
    local metres: number? = nil -- length of the route
    local best: any = nil -- your best result on it
    local driving = false
    local note, note_left = "", 0.0
    local focus = 1 -- 1 = the button, 2 = the races (in a race: cancel), 3 = drift handling
    local listed, at, top = false, 1, 1 -- the page with the races: open, the chosen one, the first one shown
    local ROWS = 7
    local bests: { any } = {}
    local done = 0
    local function look_races()
        done = 0
        for i, race in RACES do
            bests[i] = Results.find({ sx = race.x, sy = race.y, gx = race.gx, gy = race.gy }) or false
            if bests[i] then
                done += 1
            end
        end
    end
    local look_in = 0.0

    local function look()
        look_races()
        has_marker = marker()
        driving = Roam.yours() ~= nil
        metres = nil
        local line = if has_marker then gps_line() else nil
        if line ~= nil then
            local sum = 0.0
            for i = 2, #line do
                sum += math.sqrt((line[i].x - line[i - 1].x) ^ 2 + (line[i].y - line[i - 1].y) ^ 2)
            end
            metres = sum
        end
        best = nil
        if has_marker and not on then
            local x, y = pos(me())
            local ok, gx, gy = try("MAP::_GET_WAYPOINT_COORDS", "->v3")
            best = if ok then Results.find({ sx = x, sy = y, gx = gx, gy = gy }) else nil
        elseif on and Results.now ~= nil then
            best = Results.find(Results.now)
        end
    end
    local function long(m: number): string
        return if m >= 1000 then string.format("%.1f km", m / 1000) else string.format("%d m", math.floor(m / 10) * 10)
    end
    -- Why it can't begin; nil when it can.
    local function missing(): string?
        if not driving then
            return "Get in a car first"
        elseif not has_marker then
            return "Set a marker on your map first"
        elseif metres == nil then
            return "Looking for a route..."
        elseif metres < 450 then
            return "Set the marker farther away"
        end
        return nil
    end
    local function card(x: number, y: number, w: number, caption: string, value: string, ink: Colour?)
        box(x, y, w, 146, 28, CARD)
        words(x + 26, y + 46, caption, "regular", 26, ink or GREY)
        words(x + 26, y + 98, value, "bold", 46, WHITE, nil, w - 52)
    end
    local function best_card(y: number)
        box(LEFT, y, RIGHT - LEFT, 104, 28, CARD)
        if not on and not has_marker then
            local all = Results.totals()
            words(LEFT + 26, y + 34, "All your races", "regular", 26, GREY)
            local x = LEFT + 26
            for _, one in { { all.races, "finished", WHITE }, { all.gold, "Gold", MEDALS[3][2] }, { all.silver, "Silver", MEDALS[2][2] }, { all.bronze, "Bronze", MEDALS[1][2] } } do
                local n = tostring(one[1])
                words(x, y + 74, n, "bold", 34, WHITE)
                x += width(n, "bold", 34) + 10
                words(x, y + 74, one[2], "regular", 26, one[3])
                x += width(one[2], "regular", 26) + 28
            end
            return
        end
        words(LEFT + 26, y + 34, "Your best on this route", "regular", 26, GREY)
        if best == nil then
            words(LEFT + 26, y + 74, "Not finished yet", "regular", 30, WHITE)
            return
        end
        local medal = MEDALS[best.medal]
        words(LEFT + 26, y + 74, if medal ~= nil then medal[1] else "No medal", "regular", 34, if medal ~= nil then medal[2] else GREY)
        local n = tostring(best.downs)
        words(LEFT + 205, y + 74, n, "bold", 34, WHITE)
        words(LEFT + 215 + width(n, "bold", 34), y + 74, "takedowns", "regular", 26, GREY)
        words(RIGHT - 26, y + 74, string.format("%d:%02d", best.secs // 60, best.secs % 60), "bold", 34, WHITE, "right")
    end
    local function drift_row(y: number)
        local mine = focus == 3
        box(LEFT, y, RIGHT - LEFT, 100, 28, if mine then ORANGE else CARD)
        words(LEFT + 26, y + 50, "Drift handling", "regular", 26, if mine then INK else GREY)
        words(RIGHT - 26, y + 50, if mine then "< " .. Settings.drift_name() .. " >" else Settings.drift_name(), "bold", 34, if mine then INK else WHITE, "right")
    end
    local function button(y: number, text: string, ready: boolean, mine: boolean)
        box(LEFT, y, RIGHT - LEFT, 104, 52, if ready and mine then ORANGE else OFF)
        words(W / 2, y + 52, text, "bold", 42, if not ready then OFF_INK elseif mine then INK else WHITE, "center", 540)
    end
    local function races_row(y: number)
        local mine = focus == 2
        box(LEFT, y, RIGHT - LEFT, 100, 28, if mine then ORANGE else CARD)
        words(LEFT + 26, y + 50, "Races on the map", "regular", 26, if mine then INK else GREY)
        words(RIGHT - 26, y + 50, string.format("%d / %d >", done, #RACES), "bold", 34, if mine then INK else WHITE, "right")
    end
    local function races_page()
        words(LEFT, 84, "Races", "bold", 46, WHITE)
        words(RIGHT, 84, string.format("%d / %d", done, #RACES), "bold", 46, WHITE, "right")
        words(RIGHT - 20 - width(string.format("%d / %d", done, #RACES), "bold", 46), 88, "finished", "regular", 26, GREY, "right")
        for k = 0, ROWS - 1 do
            local i = top + k
            local race = RACES[i]
            if race == nil then
                break
            end
            local y, mine, won = 134 + k * 118, i == at, bests[i]
            local ink, dim = if mine then INK else WHITE, if mine then INK else GREY
            box(LEFT, y, RIGHT - LEFT, 104, 28, if mine then ORANGE else CARD)
            local below = y + 74
            if race.split ~= nil then
                words(LEFT + 26, y + 24, race.split[1], "semibold", 27, ink, nil, 558)
                words(LEFT + 26, y + 52, race.split[2], "semibold", 27, ink, nil, 558)
                below = y + 82
            else
                words(LEFT + 26, y + 36, race.name, "semibold", 34, ink, nil, 558)
            end
            words(LEFT + 26, below, string.format("%.1f km", race.km), "regular", 26, dim)
            if won then
                local medal = MEDALS[won.medal]
                words(LEFT + 150, below, if medal ~= nil then medal[1] else "No medal", "regular", 26, if medal ~= nil and not mine then medal[2] else dim)
                words(RIGHT - 26, below, string.format("%d:%02d", won.secs // 60, won.secs % 60), "bold", 28, ink, "right")
            else
                words(LEFT + 150, below, "Not finished yet", "regular", 26, dim)
            end
        end
        if note_left > 0 then
            words(W / 2, 988, note, "medium", 28, ORANGE, "center", RIGHT - LEFT)
        end
        button(1020, "Set GPS", true, true)
    end
    local function paint()
        rect(0, 0, W, H, BG)
        if not on and Roam.why ~= nil then
            sprite("emblem", W / 2 - 80, 380, 160, 160, GREY, 1, 0, 0, 1, 1)
            words(W / 2, 610, Roam.why, "bold", 46, WHITE, "center", RIGHT - LEFT)
            words(W / 2, 666, "Races are for when you roam free.", "regular", 26, GREY, "center", RIGHT - LEFT)
            return
        end
        if listed and not on then
            races_page()
            return
        end
        sprite("emblem", LEFT, 48, 88, 88, WHITE, 1, 0, 0, 1, 1)
        words(LEFT + 106, 74, NAME, "bold", 46, WHITE)
        words(LEFT + 106, 116, "Pedal to the medal and meddle on the metal!", "regular", 24, GREY, nil, RIGHT - LEFT - 106)
        if on then
            words(LEFT, 200, "Race is on", "semibold", 40, WHITE)
            card(LEFT, 236, 295, "Progress", Board.done .. "%")
            card(LEFT + 315, 236, 295, "To go", long(math.max(TRACK_M - here.s, 0)))
            card(LEFT, 398, 295, "Takedowns", takedowns .. " / " .. Goals.next())
            card(LEFT + 315, 398, 295, "Lives", Lives.left .. " / " .. Lives.all)
            button(570, "Restart event", true, focus == 1)
            button(690, "Cancel event", true, focus == 2)
            drift_row(850)
            best_card(1010)
            return
        end
        words(LEFT, 192, if has_marker then "Your marker" else "No destination", "semibold", 40, WHITE)
        words(LEFT - 3, 260, if metres ~= nil then long(metres) else "-", "bold", 88, WHITE, nil, 440)
        words(RIGHT, 192, "Your lives", "regular", 26, GREY, "right")
        words(RIGHT, 260, if metres ~= nil then tostring(Lives.count(metres)) else "-", "bold", 88, WHITE, "right")
        words(LEFT, 326, "The event follows the selected GPS route.", "regular", 26, GREY, nil, RIGHT - LEFT)
        words(LEFT, 358, "If you stray from it, you'll be reset on the route.", "regular", 26, GREY, nil, RIGHT - LEFT)
        local aims = if metres ~= nil then Goals.count_for(metres) else nil
        words(LEFT, 408, "Takedown targets", "regular", 26, GREY)
        for i, medal in MEDALS do
            card(LEFT + (i - 1) * 210, 432, 190, medal[1], if aims ~= nil then tostring(aims[i]) else "-", medal[2])
        end
        local why = missing()
        if note_left > 0 then
            words(W / 2, 604, note, "medium", 28, ORANGE, "center", RIGHT - LEFT)
        elseif why ~= nil then
            words(W / 2, 604, why, "medium", 28, GREY, "center", RIGHT - LEFT)
        end
        button(630, "Begin", why == nil, focus == 1)
        races_row(784)
        drift_row(896)
        best_card(1046)
    end

    -- A tile that opens a borrowed Weather screen, with ours over it.
    local CHANNEL = 0xC44A10D7
    local FOCUS, ACTION, OPENED, CLOSED, BACK = 0x984750E7, 0xB841988C, 0xE15DE0A1, 0xDE4D21CB, 0x728E4B44
    local UNDER = 1578688043 -- the Weather app: the game takes one extra tile per app, and Private Domicile has Settings
    local tile: number? = nil
    local tile_asked = false
    local open = false
    local ours_at = -1.0
    local pressed_at = -1.0
    local ACCEPT = { vise.joaat("INPUT_GAME_MENU_ACCEPT"), vise.joaat("INPUT_FRONTEND_ACCEPT"), vise.joaat("INPUT_CELLPHONE_SELECT") }
    local function key(fn: any, name: string): boolean
        local ok, down = pcall(fn, name)
        return ok and down == true
    end
    local NAV: { number } = {}
    for _, name in { "FRONTEND_NAV_UP", "FRONTEND_NAV_DOWN", "FRONTEND_NAV_LEFT", "FRONTEND_NAV_RIGHT", "FRONTEND_UP", "FRONTEND_DOWN",
        "FRONTEND_LEFT", "FRONTEND_RIGHT", "GAME_MENU_UP", "GAME_MENU_DOWN", "GAME_MENU_LEFT", "GAME_MENU_RIGHT", "CELLPHONE_UP",
        "CELLPHONE_DOWN", "CELLPHONE_LEFT", "CELLPHONE_RIGHT", "CELLPHONE_SCROLL_FORWARD", "CELLPHONE_SCROLL_BACKWARD" } do
        table.insert(NAV, vise.joaat("INPUT_" .. name) :: number)
    end

    local function accept()
        look()
        if M.away > 0 then
            return -- a second press would begin the next one
        elseif on then
            table.insert(pending, if focus == 1 then { restart = true } else { stop = true, cancel = true })
            M.away = 8.0
        else
            local why = missing()
            if why ~= nil then
                note, note_left = why, 3.0
            elseif #pending == 0 and not busy then
                M.away = 8.0
                table.insert(pending, { start = true, metres = metres })
            end
        end
    end
    -- Up and down between the button, the races (in a race: cancel) and the drift handling; left and right change the handling. In the list, left goes back.
    function M.press(way: string)
        if not on and Roam.why ~= nil then
            return
        end
        if listed and not on then
            if way == "LEFT" then
                listed = false
            elseif way == "UP" or way == "DOWN" then
                at = (at - 1 + (if way == "UP" then -1 else 1)) % #RACES + 1
                top = math.clamp(top, math.max(at - ROWS + 1, 1), at)
                note_left = 0
            elseif way == "ACCEPT" then
                local race = RACES[at]
                try("HUD::_SET_NEW_WAYPOINT_AT_COORD", "f32,f32,f32,i32->", race.x, race.y, race.z, 0)
                note, note_left = "The start is on your GPS", 3.0
            end
        elseif way == "UP" then
            focus = if focus == 3 and (on or #RACES > 0) then 2 else 1
        elseif way == "DOWN" then
            focus = if focus == 1 and (on or #RACES > 0) then 2 else 3
        elseif focus == 2 and not on then
            if way == "ACCEPT" or way == "RIGHT" then
                listed = true
                look_races()
            end
        elseif way == "ACCEPT" and focus < 3 then
            accept()
        elseif focus == 3 then
            Settings.turn_drift(if way == "LEFT" then -1 else 1)
        end
    end
    local function navigate()
        for _, control in NAV do
            try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, control, true)
        end
        -- Weather has nothing to select, so the phone sends no message for the button: it is read here.
        local yes = key(vise.input.pad_just_pressed, "A") or key(vise.input.just_pressed, "ENTER")
        for _, control in ACCEPT do
            local _, a = try("PAD::IS_CONTROL_JUST_PRESSED", "i32,u32->b", 0, control)
            yes = yes or a == true
        end
        if yes and now - pressed_at > 0.4 then
            pressed_at = now
            M.press("ACCEPT")
        end
        for _, way in { "UP", "DOWN", "LEFT", "RIGHT" } do
            if key(vise.input.pad_just_pressed, "DPAD_" .. way) or key(vise.input.just_pressed, way) then
                M.press(way)
            end
        end
    end
    local function launches(): number
        local n = 0
        while tile ~= nil and n < 8 do
            local ok, got = pcall(vise.gameui.phone.app_poll, tile)
            if not ok or got ~= tile then
                break
            end
            n += 1
        end
        return n
    end
    local function messages()
        local ok, waiting_now = try("UIEVENTS::EVENTS_UI_IS_PENDING", "u32->b", CHANNEL)
        if not ok or not waiting_now then
            return
        end
        launches() -- older ones do not count
        local msg = buffer.create(128)
        local fine, got = try("UIEVENTS::EVENTS_UI_PEEK_MESSAGE", "u32,buf->b", CHANNEL, msg)
        if not fine or not got then
            return
        end
        local kind, arg = buffer.readu32(msg, 0), buffer.readu32(msg, 8)
        if kind == FOCUS then
            if arg ~= 0 then
                open = false -- back on the home screen
            end
        elseif kind ~= ACTION then
            return
        elseif arg == OPENED then
            if not open and (launches() > 0 or now - ours_at < 0.5) then
                open, pressed_at, focus, listed = true, now, 1, false
                look()
            end
        elseif arg == BACK and open and listed and not on then
            try("UIEVENTS::EVENTS_UI_POP_MESSAGE", "u32->", CHANNEL) -- from the list back to the first page
            listed = false
        elseif arg == CLOSED or arg == BACK then
            open = false
        elseif open then
            -- Taken out of the queue, so the screen underneath does not act on it.
            try("UIEVENTS::EVENTS_UI_POP_MESSAGE", "u32->", CHANNEL)
        end
    end

    M.away = 0.0 -- seconds left to get the phone put away
    local PHONE = vise.joaat("INPUT_PHONE")
    local locked = false
    local next_press = 0.0
    function M.tick(dt: number)
        now += dt
        local g = vise.gameui
        if g == nil or g.phone == nil or g.phone.app_add == nil then
            return
        end
        load_pictures()
        if not tile_asked then
            tile_asked = true
            local ok, id, why = pcall(g.phone.app_add, NAME, NAME, if pics.emblem ~= nil then pics.emblem.key else 0, UNDER)
            tile = if ok and type(id) == "number" and id ~= 0 then id else nil
            log("app tile: " .. tostring(tile ~= nil) .. " " .. tostring(why))
        end
        local ok, s = pcall(g.phone.screen_state)
        if ok and type(s) == "table" and s.focused_app_kind == "vise_app" and s.focused_app_id == tile then
            ours_at = now
        elseif ok and type(s) == "table" and s.focused_app_id ~= nil and s.focused_app_id ~= tile then
            ours_at = -1.0 -- only scrolled past
        end
        messages()
        local lock = not on and Roam.why ~= nil
        if tile ~= nil and lock ~= locked then
            locked = lock
            local fine, did, wrong = pcall(g.phone.app_lock, tile, lock)
        end
        note_left -= dt
        if open and g.phone.is_open() == false then
            open = false
        end
        if on and (busy or Intro.left > 0) then -- while a race is being set up the phone goes away, however the race was started, and stays there
            try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, PHONE, true)
            if M.away <= 0 and Racer.phone_out() then
                M.away = 8.0
            end
        end
        if M.away > 0 then
            M.away = if not Racer.phone_out() then 0.0 else M.away - dt
            if M.away > 0 and now > next_press then
                next_press = now + 0.6
                try("PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", 0, vise.joaat("INPUT_GAME_MENU_CANCEL"), 1.0)
            end
        end
        if open then
            look_in -= dt
            if look_in <= 0 then
                look_in = 0.5
                look()
            end
            navigate()
            frame(paint)
        else
            detach()
        end
    end
    
    function M.unload()
        pcall(detach)
        if tile ~= nil then
            pcall(vise.gameui.phone.app_remove, tile)
        end
    end
    return M
end)()

local function frame(dt: number)
    if on then
        environment(false)
    end
    Screen.step(dt)
    Marks.step()
    Dot.step()
    Banner.load_step()
    Screen.under(dt)
    Sparks.step(dt)
    Banner.step()
    Screen.over()
    Effects.step(dt, down_at ~= nil and not Respawn.placed or slow_until ~= nil)
    Course.pin_back()
    if on then
        Course.arrows.step()
    end
    if busy then
        return
    end
    Spawns.tidy()
    local p = table.remove(pending, 1)
    if p ~= nil then
        command(p)
        return
    end
    if on then
        tick(dt)
        if on and not busy and you ~= nil and Intro.ending <= 0 then
            Sparks.look(dt)
        end
    else
        if Racer.owed ~= nil and clock > Racer.owed_at then
            local car = Racer.owed :: string
            Racer.owed = nil
            if alive(car) then
                Racer.give_back(car)
            end
        end
        if #Racer.riders > 0 and clock > Racer.safe_till then
            Racer.free_riders()
        end
        Roam.step(dt)
        Races.step(dt)
    end
end
vise.on_tick(function(dt: number)
    if vise.native.available() then
        clock += dt
        Guard.rest -= dt
        if on or Guard.rest <= 0 then
            Guard.run("race", frame, dt)
        end
    end
end)

-- On its own, so the phone goes on while the race is being set up.
vise.on_tick(function(dt: number)
    if vise.native.available() then
        Guard.run("phone", App.tick, dt)
    end
end)

vise.on_unload(function()
    App.unload()
    stop("unload")
    if alive(Racer.owed) then
        Racer.give_back(Racer.owed :: string)
    end
    Racer.free_riders()
    Races.clear()
    pcall(GameUI.map.remove_style, "road_rage_near")
    pcall(GameUI.map.remove_style, "road_rage_race")
    pcall(GameUI.map.remove_row, "road_rage")
    Roam.leave()
    pcall(GameUI.map.remove_style, "road_rage_rival")
    Effects.stop()
    Held.release()
end)

log("1.2 loaded")


