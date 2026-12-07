local function bfs(graph, start)
    local dists = {}
    dists[start] = 0

    local q = {start}
    local head = 1
    local seen = {corner = true}

    while head <= #q do
	local node = q[head]
	head = head + 1

	for _, edge in ipairs(graph[node]) do
	    if not seen[edge] then
		seen[edge] = true
		table.insert(q, edge)
		dists[edge] = dists[node] + 1
	    end
	end
    end

    return dists
end

local function find_adjacents(corners, dists)
    local a, b, c
    a = corners[1]
    local width = math.min(dists[a][corners[2]], dists[a][corners[3]])

    if dists[a][corners[2]] == width then
	b = corners[2]
	if dists[a][corners[3]] == width then
	    c = corners[3]
	else
	    c = corners[4]
	end
    else
	b = corners[3]
	c = corners[4]
    end

    return a, b, c, width
end

local function compute_coords(da, db, dc, width)
    local x = (da - db + width) / 2
    local y = (da - dc + width) / 2
    return x, y
end

local function transform(x, y, sx, sy, flip)
    if flip then
	x, y = y, x
    end

    return sx * x, sy * y
end

local function main ()
    -- Build the graph
    local graph = {}
    for line in io.lines() do
	for node, edges in string.gmatch(line, "(%d+)-([%d,]+)") do
	    graph[node] = graph[node] or {}
	    for edge in string.gmatch(edges, "[^,]+") do
		table.insert(graph[node], edge)
		graph[edge] = graph[edge] or {}
		table.insert(graph[edge], node)
	    end
	end
    end

    local corners = {}
    for node, edges in pairs(graph) do
	if #edges == 2 then
	    table.insert(corners, node)
	end
    end

    assert(#corners == 4, "Squares have four corners, idiot")

    local dists = {}
    for _, corner in ipairs(corners) do
	dists[corner] = bfs(graph, corner)
    end

    -- We know the corners, but we don't know their coordinates. To find them,
    -- we try all possible combinations and see if the coordinates of the lights
    -- line up correctly.
    -- We start by selecting arbitrary adjacent corners
    local a, b, c, width = find_adjacents(corners, dists)

    -- Compute tentative coordinates
    local coords = {}
    for _, id in ipairs({"1", "2", "3"}) do
	local da, db, dc = dists[a][id], dists[b][id], dists[c][id]
	local x, y = compute_coords(da, db, dc, width)

	coords[id] = {x, y}
    end

    local expected = {}
    expected["1"] = {47, 30}
    expected["2"] = {29, 59}
    expected["3"] = {56, 35}

    -- Select an arbitrary light to serve as the origin
    local x_origin = expected["1"][1]
    local y_origin = expected["1"][2]

    -- Try all 8 combinations of rotations and axis flips to find the orientation
    -- that lines up with the given coordinates
    for sx = -1, 1, 2 do
	for sy = -1, 1, 2 do
	    for flip = 0, 1 do
		local x1, y1 = transform(coords["1"][1], coords["1"][2], sx, sy, flip==1)
		local x_offset = x_origin - x1
		local y_offset = y_origin - y1

		local is_valid = true

		for id, xy in pairs(coords) do
		    local x, y = transform(xy[1], xy[2], sx, sy, flip==1)

		    local true_x, true_y = expected[id][1], expected[id][2]
		    if x + x_offset ~= true_x or y + y_offset ~= true_y then
			is_valid = false
			break
		    end
		end

		if is_valid then
		    local da, db, dc = dists[a]["2026"], dists[b]["2026"], dists[c]["2026"]
		    local x, y = compute_coords(da, db, dc, width)

		    x, y = transform(x, y, sx, sy, flip==1)

		    local res_x, res_y = x + x_offset, y + y_offset

		    print(string.format("%d,%d", res_x, res_y))
		    break
		end
	    end
	end
    end
end

main()
