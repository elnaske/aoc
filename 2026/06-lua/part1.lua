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
local function main ()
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

    for node, dist in pairs(dists[corners[1]]) do
	if dist == dists[corners[2]][node]
	    and dist == dists[corners[3]][node]
	    and dist == dists[corners[4]][node] then
	    print(node)
	end
    end
end

main()
