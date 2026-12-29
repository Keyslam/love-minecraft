local function toRegionIndex(x, y, z)
    return (x + 1) + (y + 1) * 3 + (z + 1) * 9 + 1
end

return toRegionIndex
