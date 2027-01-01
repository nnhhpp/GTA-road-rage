--!strict
-- Part of Road Rage: arrows and checkpoints.
-- The game's own glowing shapes in the world, the ones its street races use. GRAPHICS::_CREATE_MARKER takes a block of data; layout read from the code of 1.0.2.1.
-- A buffer stays where it is in memory, 8 bytes after the address that tostring gives; that is checked before anything is handed over.
local Shapes = { ARROW = 0x0C5B4035, broken = false }
local function soft(name: string, sig: string, ...: any): (boolean, any)
    return pcall(vise.native.call, name, sig, ...)
end
function Shapes.block(lo: number, hi: number, fill: (b: buffer, o: number) -> ()): (string?, any)
    local function where(b: buffer): number
        return (tonumber(string.match(tostring(b), "0x(%x+)") or "0", 16) or 0) + 8
    end
    local kind, b = buffer.create(24), buffer.create(112)
    buffer.writeu32(kind, 16, lo)
    buffer.writeu32(kind, 20, hi)
    local at, o = where(kind), (8 - where(b) % 16) % 16 -- the places in it must lie on 16 bytes
    buffer.writeu32(b, o, at % 4294967296)
    buffer.writeu32(b, o + 4, at // 4294967296)
    fill(b, o)
    local ok, seen = pcall(vise.memory.read, at + 16, 8)
    local ok2, seen2 = pcall(vise.memory.read, where(b) + o, 8)
    if not ok or not ok2 or buffer.readu32(seen, 0) ~= lo or buffer.readu32(seen, 4) ~= hi or buffer.readu32(seen2, 0) ~= at % 4294967296 then
        Shapes.broken = true
        vise.log("road rage: no arrows: a buffer is not where it should be")
        return nil, nil
    end
    return string.format("0x%X", where(b) + o), { kind, b } -- the second one keeps both alive during the call
end
function Shapes.show(block: string?, keep: any): number?
    if block == nil then
        return nil
    end
    local ok, id = soft("GRAPHICS::_CREATE_MARKER", "u64->i32", block)
    if not ok or type(id) ~= "number" or id == 0 then
        return nil
    end
    local how, keep2 = Shapes.block(0x6A97A58F, 0x6591D42C, function(b, o)
        buffer.writeu32(b, o + 8, 1)
    end)
    if how ~= nil then
        soft("GRAPHICS::_MODIFY_MARKER", "i32,u64->b", id, how)
    end
    return if keep ~= nil and (how == nil or keep2 ~= nil) then id else nil -- naming them here keeps the buffers alive until now
end
-- Angles in radians. An arrow stands upright and points up; turned by a quarter round y it points to the right of its heading.
function Shapes.make(which: number, x: number, y: number, z: number, ry: number, rz: number, wide: number, high: number): number?
    if Shapes.broken then
        return nil
    end
    local block, keep = Shapes.block(0x474B79D6, 0x5BEAAD65, function(b, o)
        buffer.writeu32(b, o + 8, which)
        buffer.writeu32(b, o + 40, 0x0490DEB3) -- pink
        for k, v in { [24] = x, [28] = y, [32] = z, [60] = ry, [64] = rz, [72] = wide, [76] = wide, [80] = high, [88] = 1 } do
            buffer.writef32(b, o + k, v)
        end
    end)
    return Shapes.show(block, keep)
end
-- The glowing column of a checkpoint with its dot on the radar; the last one has the finish flag instead.
function Shapes.checkpoint(x: number, y: number, z: number, finish: boolean): number?
    if Shapes.broken then
        return nil
    end
    return Shapes.show(Shapes.block(0x0E7E7522, 0xE13A804E, function(b, o)
        for k, v in { [8] = x, [12] = y, [16] = z } do
            buffer.writef32(b, o + k, v)
        end
        buffer.writeu8(b, o + 24, if finish then 1 else 0)
    end))
end
function Shapes.drop(id: number)
    soft("GRAPHICS::_REMOVE_MARKER", "i32->b", id)
end
return Shapes
