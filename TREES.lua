$once$
local function linear_gradient(t, n) if n == nil then n = 2 end local r = {}; for i = 1, #t-1 do for j = 1, n do local rt = {}; for k = 1, n do table.insert(rt, t[i]); end for k = n, n-j+2, -1 do rt[k] = t[i+1]; end table.insert(r, rt); end end table.insert(r, t[#t]); return r; end
trunk = {}; branches ={}; leaves = {}

trunk["blocks"] = {blocks.oak_wood, blocks.oak_wood, blocks.oak_wood, blocks.oak_wood, blocks.oak_wood, blocks.spruce_fence}
trunk["bark_blocks"] = {blocks.spruce_wall_sign}
trunk["outside_blocks"] = {blocks.spruce_fence}
branches["blocks"] = {blocks.spruce_planks, blocks.spruce_stairs, blocks.spruce_slab, blocks.spruce_trapdoor}
branches["bark_blocks"] = {}
branches["outside_blocks"] = {blocks.spruce_fence}
leaves["blocks"] = {blocks.oak_leaves, blocks.spruce_leaves}
leaves["outside_blocks"] = {blocks.azalea_leaves, blocks.short_grass}
oriented_blocks = {blocks.spruce_fence, blocks.spruce_wall_sign}

trunk["count"] = {1, 1}
trunk["algorithm"] = 2      --  1 - 2
trunk["bark_density"] = 25
branches["algorithm"] = 3      -- 1 - 3
branches["curve_algorithm"] = 1      -- 1 - 2
branches["bark_density"] = 25
branches["gradient_mode"] = 0 -- 0 - 2
branches["convexity"] = 1      -- 1 - 3
branches["branching_count"] = {0, 1}
branches["branching_length_coef"] = {0.4, 0.8}
branches["grouping"] = {0.2, 0.4}
branches["compression"] = 1.0
branches["min_height"] = 5
branches["max_height_coef"] = 0.9
branches["enable_stabilization"] = 1
leaves["start_y"] = -100
leaves["end_y"] = 100
leaves["compression"] = 1.0
leaves["start_x%"] = 100
leaves["algorithm"] = 8     --  1 - 7
leaves["spawn_density"] = 100
leaves["quality"] = 10      -- 1 - 10

branches["enable_leaves_only_on_vertical_branches"] = 0
branches["vertical_branches_count_per_branch"] = {0, 0}
branches["vertical_branches_length"] = {1, 2}
branches["vertical_branches_blocks"] = {blocks.oak_fence}

leaves["algo7_width"] = 1
leaves["algo8_count"] = {4, 6}
leaves["algo8_tilt_coef"] = {1.0, 1.0}




-- Slider parameters
trunk["min_height"] = $int(Trunk Min Height, 18, 5, 100)$
trunk["max_height"] = $int(Trunk Max Height, 22, 3, 100)$
trunk["min_curve"] = $int(Trunk Min Curve, 0, 0, 120)$
trunk["max_curve"] = $int(Trunk Max Curve, 20, 0, 120)$
trunk["min_width"] = $int(Trunk Min Width, 0, 0, 50)$
trunk["max_width"] = $int(Trunk Max Width, 8, 0, 50)$
trunk["generate_leaves"] = $int(Trunk Generate Leaves, 1, 0, 1)$


branches["min_count"] = $int(Branches Min Count, 3, 0, 300)$
branches["max_count"] = $int(Branches Max Count, 5, 0, 300)$
branches["min_length"] = $int(Branches Min Length, 4, 2, 100)$
branches["max_length"] = $int(Branches Max Length, 8, 2, 100)$
branches["min_curve"] = $int(Branches Min Curve, 30, -90, 90)$
branches["max_curve"] = $int(Branches Max Curve, 45, -90, 90)$
branches["min_width"] = $int(Branches Min Width, 0, 0, 50)$
branches["max_width"] = $int(Branches Max Width, 3, 0, 50)$
branches["generate_leaves"] = $int(Branches Generate Leaves, 1, 0, 1)$

leaves["density"] = $int(Leaves Density, 55, 0, 100)$
leaves["outside_density"] = $int(Leaves Outside Density, 50, 0, 100)$
leaves["min_width"] = $int(Leaves Min Width, 2, 1, 30)$
leaves["max_width"] = $int(Leaves Max Width, 4, 1, 30)$
leaves["min_start_height"] = $int(Leaves Min Start Height, 3, 0, 30)$
leaves["max_start_height"] = $int(Leaves Max Start Height, 3, 0, 30)$


-- Code begins here
trunk["min_count"] = trunk.count[1]
trunk["max_count"] = trunk.count[2]
branches["min_branching_count"] = branches["branching_count"][1]
branches["max_branching_count"] = branches["branching_count"][2]
branches["min_branching_length_coef"] = branches["branching_length_coef"][1]
branches["max_branching_length_coef"] = branches["branching_length_coef"][2]
branches["min_vertical_branches_length"] = branches["vertical_branches_length"][1]
branches["max_vertical_branches_length"] = branches["vertical_branches_length"][2]
branches["min_vertical_branches_count_per_branch"] = branches["vertical_branches_count_per_branch"][1]
branches["max_vertical_branches_count_per_branch"] = branches["vertical_branches_count_per_branch"][2]
leaves["min_height"] = math.random(leaves["min_start_height"], leaves["max_start_height"])
if leaves["compression"] == 0 then leaves["compression"] = 1 end

local noise_seed = math.random(1, 100000)
local trunk_blocks = {}
local branches_start_blocks = {}
local branches_blocks = {}
local solid_blocks = {}
local trunk_leaves_blocks = {}
local branches_leaves_blocks = {}
local leaves_pr = {}
local width_sphere = {}
local outside_width_sphere = {}
local width_circle = {}
local blocks_to_orient = {}
local branches_algo3_orientation = {}
local oriented_blocks_set = {}
local real_leaves_blocks = {}
local real_outside_leaves_blocks = {}
local outside_leaves_blocks = {}
local normal_vectors = {}
local need_normal_vectors = false
local leaves_max_height = leaves.min_height
local leaves_min_height = 999999
if oriented_blocks ~= nil then
	for _, v in pairs(oriented_blocks) do
		oriented_blocks_set[v] = true
	end
end



local function dsin(angle)
	return math.sin(angle/180*math.pi)
end

local function dcos(angle)
	return math.cos(angle/180*math.pi)
end

local function dtan(angle)
	return dsin(angle)/dcos(angle)
end

local function ceil(num)
	return math.ceil(num)
end

local function shuffle(t)
	for i = #t, 2, -1 do
		local j = math.random(i)
		t[i], t[j] = t[j], t[i]
	end
end

local function to_id(x0, y0, z0)
    return (x0 - x - 1000) * 2000 * 2000 + (y0 - y - 1000) * 2000 + (z0 - z - 1000)
end

local function from_id(id)
    local dz = (id + 2000) % 2000 - 1000
    local rest = (id - dz + 1000) / 2000
    local dy = (rest + 2000 * 1000) % 2000 - 1000
	rest = (rest - dy + 1000) / 2000
    local dx = (rest + 2000 * 1000 ) % 2000 - 1000
    return {dx + x, dy + y, dz + z}
end

local function num_sign(x)
	if x == 0 then return 0
	elseif x > 0 then return 1
	else return -1 end
end

local function printf(...)
    local args = {...}
    print(table.concat(args, " "))
end

local function rel_sum(x, y, m)
   return (x+y)/(1+(x*y)/(m*m))
end

local function set_block(x, y, z, block, tags)
	if type(block) == "table" then block = block[math.random(1, #block)] end
	if tags ~= nil then
		block = withBlockProperty(block, table.unpack(tags))
		setBlock(x, y, z, block)
	elseif oriented_blocks_set[block] then table.insert(blocks_to_orient, {x, y, z, block})
	else setBlock(x, y, z, block) end
end

local function branch_algorithm(x, branch_curve)
	if branches.curve_algorithm == 1 then
		return (-(1 - (dsin(branch_curve)*x)^2)^0.5 + 1) * num_sign(branch_curve)
	elseif branches.curve_algorithm == 2 then
		return branch_curve/45*x
	end
end

local function round(a)
	if a - math.floor(a) >= 0.5 then return math.ceil(a) end
	return math.floor(a)
end

local function normalize_vector(a)
	if a[1] == 0 and a[2] == 0 and a[3] == 0 then return {0, 0, 0} end
	local s = (a[1]^2 + a[2]^2 + a[3]^2)^0.5
	return {a[1] / s, a[2] / s, a[3] / s}
end

local function vector_add(vec1, vec2)
	vec1[1] = vec1[1] + vec2[1]
	vec1[2] = vec1[2] + vec2[2]
	vec1[3] = vec1[3] + vec2[3]
end

local function select_block(blocks, d)
	return blocks[math.ceil(d * #blocks)]
end

local function generate_trunk()
    local trunk_count = math.random(trunk.min_count, trunk.max_count)
    for j = 1, trunk_count do
        local curr_x, curr_y, curr_z
        local trunk_x, trunk_y, trunk_z

		if isSolid(getBlock(x,y,z)) then
			curr_x, curr_y, curr_z = x, y+1, z
			trunk_x, trunk_y, trunk_z = x, y+1, z
        else
			curr_x, curr_y, curr_z = x, y, z
			trunk_x, trunk_y, trunk_z = x, y, z
		end


        local curr_height = 1
        local trunk_curve_angle = math.random(0, 360)
        local trunk_height = math.random(trunk.min_height, trunk.max_height)
        local trunk_curve = math.random(trunk.min_curve, trunk.max_curve)
		local bark_blocks_temp = {}

		local function _set_block(curr_x, curr_y, curr_z)
			set_block(curr_x, curr_y, curr_z, select_block(trunk.blocks, curr_height/trunk_height))
		end

		local function add_bark(curr_x, curr_y, curr_z, dl)
			if solid_blocks[to_id(curr_x + 1, curr_y, curr_z)] == nil and not isSolid(getBlock(curr_x + 1, curr_y, curr_z)) and math.random(1, 100) <= trunk.bark_density then
				table.insert(bark_blocks_temp, {curr_x + 1, curr_y, curr_z, dl})
			end
			if solid_blocks[to_id(curr_x - 1, curr_y, curr_z)] == nil and not isSolid(getBlock(curr_x - 1, curr_y, curr_z)) and math.random(1, 100) <= trunk.bark_density then
				table.insert(bark_blocks_temp, {curr_x - 1, curr_y, curr_z, dl})
			end
			if solid_blocks[to_id(curr_x, curr_y, curr_z + 1)] == nil and not isSolid(getBlock(curr_x, curr_y, curr_z + 1)) and math.random(1, 100) <= trunk.bark_density then
				table.insert(bark_blocks_temp, {curr_x, curr_y, curr_z + 1, dl})
			end
			if solid_blocks[to_id(curr_x, curr_y, curr_z - 1)] == nil and not isSolid(getBlock(curr_x, curr_y, curr_z - 1)) and math.random(1, 100) <= trunk.bark_density then
				table.insert(bark_blocks_temp, {curr_x, curr_y, curr_z - 1, dl})
			end
		end

        local function one_block_generate()
            local curr_width = (dtan(trunk_height-curr_height)/trunk_height*45) * (trunk.max_width - trunk.min_width) + trunk.min_width
			_set_block(curr_x, curr_y, curr_z)
            table.insert(trunk_blocks, {curr_x, curr_y, curr_z})
            table.insert(branches_start_blocks, {curr_x, curr_y, curr_z, curr_height, trunk_height})
			solid_blocks[to_id(curr_x, curr_y, curr_z)] = true
			if trunk.bark_density > 0 and #trunk.bark_blocks > 0 then
				add_bark(curr_x, curr_y, curr_z, curr_height/trunk_height)
			end

            if curr_width <= 5 then
                table.insert(trunk_leaves_blocks, {curr_x, curr_y, curr_z})
				leaves_pr[to_id(curr_x, curr_y, curr_z)] = curr_height/trunk_height
				if need_normal_vectors then
					normal_vectors[to_id(curr_x, curr_y, curr_z)] = normalize_vector({math.random(-1, 1), 0, math.random(-1, 1)})
				end
            end


            -- width blocks
            local n = 1
			local r = 1
            local temp_r, temp_n = 0, 0
            while temp_n < curr_width do
                if width_circle[temp_r] == nil then
					width_circle[temp_r] = {}
					for tx = -temp_r,temp_r do
						for ty = -temp_r,temp_r do
							if tx^2 + ty^2 <= temp_r^2 and  tx^2 + ty^2 > (temp_r-1)^2 then
								table.insert(width_circle[temp_r], {tx, ty})
							end
						end
				    end
					shuffle(width_circle[temp_r])
			    end
			    temp_n = temp_n + #width_circle[temp_r]
			    temp_r = temp_r + 1
            end

			local last_ci = 0
            local circle = {}
            while n+1 <= curr_width do
                circle = {}
			    for k, v in pairs(width_circle[r]) do
                    circle[k] = v
                end

				if trunk.algorithm == 1 then
					shuffle(circle)
				end
				for ci=1,#circle do
				   local xi, zi = circle[ci][1], circle[ci][2]
				    if not isSolid(getBlock(curr_x + xi, curr_y, curr_z + zi)) then
			            _set_block(curr_x + xi, curr_y, curr_z + zi)
                        table.insert(trunk_blocks, {curr_x + xi, curr_y, curr_z + zi})
						solid_blocks[to_id(curr_x+xi, curr_y, curr_z+zi)] = true
                        if temp_r - r <= 1 then
                            table.insert(trunk_leaves_blocks, {curr_x + xi, curr_y, curr_z + zi})
							leaves_pr[to_id(curr_x+xi, curr_y, curr_z+zi)] = curr_height/trunk_height
                        end
						if need_normal_vectors then
							normal_vectors[to_id(curr_x + xi, curr_y, curr_z + zi)] = normalize_vector({xi, 0, zi})
						end
						if trunk.bark_density > 0 and #trunk.bark_blocks > 0 then
							add_bark(curr_x + xi, curr_y, curr_z + zi, curr_height/trunk_height)
						end
					end
					last_ci = ci
               	 	if n+1 > curr_width then break end
					n = n+1
				end
				r = r+1
            end

			if #trunk.outside_blocks > 0 then
				for ci = last_ci+1,#circle do
					if n <= curr_width then
						local xi, zi = circle[ci][1], circle[ci][2]
						if not isSolid(getBlock(curr_x + xi, curr_y, curr_z + zi)) then
							set_block(curr_x + xi, curr_y, curr_z + zi, select_block(trunk.outside_blocks, curr_height/trunk_height))
							table.insert(trunk_blocks, {curr_x + xi, curr_y, curr_z + zi})
							solid_blocks[to_id(curr_x+xi, curr_y, curr_z+zi)] = true
							n = n + 0.2
						end
					else break end
				end
			end
        end

        for i = 1, trunk_height do
            one_block_generate()
            curr_x = trunk_x + math.floor(curr_height * dsin(i/trunk_height * trunk_curve/2) * dcos(trunk_curve_angle))
            curr_z = trunk_z + math.floor(curr_height * dsin(i/trunk_height * trunk_curve/2) * dsin(trunk_curve_angle))
            curr_y = trunk_y + math.floor(curr_height * dcos(i/trunk_height * trunk_curve/2))
			curr_height = curr_height + 1
        end

		for i = 1, #bark_blocks_temp do
			curr_x, curr_y, curr_z = bark_blocks_temp[i][1], bark_blocks_temp[i][2], bark_blocks_temp[i][3]
			if solid_blocks[to_id(curr_x, curr_y, curr_z)] == nil and not isSolid(getBlock(curr_x, curr_y, curr_z)) then
				set_block(curr_x, curr_y, curr_z, select_block(trunk.bark_blocks, bark_blocks_temp[i][4]))
			end
		end
    end
end

local function generate_branches()
    local branches_count = math.random(branches.min_count, branches.max_count)
    local branches_start_count = {}
    for i = 1, #branches_start_blocks do
        branches_start_count[i] = 0
    end

	local branches_start_min_height = {}
	for i = 1, #branches_start_blocks do
		if branches_start_blocks[i][4] >= branches.min_height and branches_start_blocks[i][4] <= branches_start_blocks[i][5] * branches.max_height_coef then
			table.insert( branches_start_min_height, i)
		end
	end

	if #branches_start_min_height == 0 then
    	return
	end

	local stab_angle = math.random(0, 360)


    for i = 1, branches_count do
        if math.random() <= math.random(branches.grouping[1], branches.grouping[2]) then
			local places_for_grouping = {}
            for j = 1, #branches_start_min_height do
                if branches_start_count[branches_start_min_height[j]] > 0 then
                    table.insert(places_for_grouping, branches_start_min_height[j])
                end
            end
			if #places_for_grouping > 0 then
				shuffle(places_for_grouping)
				branches_start_count[places_for_grouping[1]] = branches_start_count[places_for_grouping[1]] + 1
			else
				local tt = branches_start_min_height[math.random(1, #branches_start_min_height)]
				branches_start_count[tt] = branches_start_count[tt] + 1
			end
        else
            local tt = branches_start_min_height[math.random(1, #branches_start_min_height)]
            branches_start_count[tt] = branches_start_count[tt] + 1
        end
    end



    local is_in_trunk_dict = {}
    for _, block in ipairs(trunk_blocks) do
       is_in_trunk_dict[to_id(block[1], block[2], block[3])] = true
    end


	local bark_blocks_temp = {}
	local function add_bark(curr_x, curr_y, curr_z, dl)
		if solid_blocks[to_id(curr_x + 1, curr_y, curr_z)] == nil and not isSolid(getBlock(curr_x + 1, curr_y, curr_z)) and math.random(1, 100) <= branches.bark_density then
			table.insert(bark_blocks_temp, {curr_x + 1, curr_y, curr_z, dl})
		end
		if solid_blocks[to_id(curr_x - 1, curr_y, curr_z)] == nil and not isSolid(getBlock(curr_x - 1, curr_y, curr_z)) and math.random(1, 100) <= branches.bark_density then
			table.insert(bark_blocks_temp, {curr_x - 1, curr_y, curr_z, dl})
		end
		if solid_blocks[to_id(curr_x, curr_y + 1, curr_z)] == nil and not isSolid(getBlock(curr_x, curr_y + 1, curr_z)) and math.random(1, 100) <= branches.bark_density then
			table.insert(bark_blocks_temp, {curr_x, curr_y + 1, curr_z, dl})
		end
		if solid_blocks[to_id(curr_x, curr_y - 1, curr_z)] == nil and not isSolid(getBlock(curr_x, curr_y - 1, curr_z)) and math.random(1, 100) <= branches.bark_density then
			table.insert(bark_blocks_temp, {curr_x, curr_y - 1, curr_z, dl})
		end
		if solid_blocks[to_id(curr_x, curr_y, curr_z + 1)] == nil and not isSolid(getBlock(curr_x , curr_y, curr_z + 1)) and math.random(1, 100) <= branches.bark_density then
			table.insert(bark_blocks_temp, {curr_x, curr_y, curr_z + 1, dl})
		end
		if solid_blocks[to_id(curr_x, curr_y, curr_z - 1)] == nil and not isSolid(getBlock(curr_x , curr_y, curr_z - 1)) and math.random(1, 100) <= branches.bark_density then
			table.insert(bark_blocks_temp, {curr_x, curr_y, curr_z - 1, dl})
		end
	end

	local stab_angles = {}
	local prev_angle = math.random(0, 360)
	local _k = 1
	if branches.enable_stabilization == 1 then
		for i = 1, #branches_start_count do
			for j = 1, branches_start_count[i] do
				local _t = 0
				if branches_count % 2 == 1 then
					_t = prev_angle + 360/branches_count * (branches_count-1)/2
				else
					_t = prev_angle + 360/branches_count * (branches_count/2 + (_k+1)%2)
				end
				prev_angle = _t
				table.insert(stab_angles, _t)
				_k = _k + 1
			end
		end
		shuffle(stab_angles)
	end

	_k = 1
    for iii = 1, #branches_start_count do
        while branches_start_count[iii] >= 1 do
            local curr_x, curr_y, curr_z = branches_start_blocks[iii][1], branches_start_blocks[iii][2], branches_start_blocks[iii][3]
            local trunk_x, trunk_y, trunk_z, curr_height, trunk_height = branches_start_blocks[iii][1], branches_start_blocks[iii][2], branches_start_blocks[iii][3], branches_start_blocks[iii][4], branches_start_blocks[iii][5]
 			local branch_length = math.min(math.max((trunk_height-curr_height)/trunk_height + math.random(-0.1, 0.1) ,0), 1) * (branches.max_length - branches.min_length) + branches.min_length
			local branch_curve_angle = math.random(0, 360)
			if branches.enable_stabilization == 1 then
				branch_curve_angle = stab_angles[_k] + math.random(-30/branches_count, 30/branches_count)
				_k = _k + 1
			end
            local branch_curve = math.random(branches.min_curve, branches.max_curve)
           	local curr_branch_main_blocks = {}


            local function one_block_generate(curr_length, _angle)

				local function _set_block(curr_x, curr_y, curr_z, _blocks)
					if branches.gradient_mode == 1 then
						set_block(curr_x, curr_y, curr_z, select_block(_blocks, (curr_height/trunk_height + curr_length/branch_length * (1 - curr_height/trunk_height))))
					else
						set_block(curr_x, curr_y, curr_z, select_block(_blocks, curr_length/branch_length))
					end
				end

                local curr_width = branches.min_width + dtan((branch_length - curr_length) / branch_length * 45) * (branches.max_width - branches.min_width)
				if branches.algorithm == 3 then curr_width = 0 end
				table.insert(curr_branch_main_blocks, {curr_x, curr_y, curr_z, curr_length})
                if is_in_trunk_dict[to_id(curr_x, curr_y, curr_z)] == nil and getBlock(curr_x, curr_y, curr_z) == blocks.air then
                _set_block(curr_x, curr_y, curr_z, branches.blocks)
    				if branches["generate_leaves"] == 1 and branches.enable_leaves_only_on_vertical_branches == 0 then
						table.insert(branches_leaves_blocks, {curr_x, curr_y, curr_z})
    					leaves_pr[to_id(curr_x, curr_y, curr_z)] = curr_length/branch_length
    				end
					if need_normal_vectors and _angle ~= nil then
						normal_vectors[to_id(curr_x, curr_y, curr_z)] = {dsin(_angle), 0, -dcos(_angle)}
					end
					if branches.bark_density > 0 and #branches.bark_blocks > 0  then
						if branches.gradient_mode == 1 then add_bark(curr_x, curr_y, curr_z, (curr_height/trunk_height + curr_length/branch_length * (1 - curr_height/trunk_height)) )
						else add_bark(curr_x, curr_y, curr_z, curr_length/branch_length ) end
					end
					solid_blocks[to_id(curr_x, curr_y, curr_z)] = true
                    table.insert(branches_blocks, {curr_x, curr_y, curr_z})
                end

                local n = 1
    			local r = 1
                local temp_r, temp_n = 0, 0
                while temp_n < curr_width do
                    if width_circle[temp_r] == nil then
    					width_circle[temp_r] = {}
    					for tx = -temp_r,temp_r do
    						for ty = -temp_r,temp_r do
    							if tx^2 + ty^2 <= temp_r^2 and  tx^2 + ty^2 > (temp_r-1)^2 then
    								table.insert(width_circle[temp_r], {tx, ty})
    							end
    						end
    				    end
    					shuffle(width_circle[temp_r])
    			    end
    			    temp_n = temp_n + #width_circle[temp_r]
    			    temp_r = temp_r + 1
                end

                local last_ci = 0
                local circle = {}
                while n + 1 <= curr_width do
                    circle = {}
    			    for k, v in pairs(width_circle[r]) do
                        circle[k] = v
                    end
    				if branches.algorithm == 1 then
						shuffle(circle)
					end
    				for ci=1,#circle do
    			        local xi, zi = circle[ci][1], circle[ci][2]
    			        local xr = math.floor(curr_x + xi * dcos(branch_curve_angle))
    			        local zr = math.floor(curr_z + xi * dsin(branch_curve_angle))
    			        local yr = curr_y + zi
                        if is_in_trunk_dict[to_id(xr, yr, zr)] == nil and getBlock(xr, yr, zr) == blocks.air then
                        	_set_block(xr, yr, zr, branches.blocks)
        					if branches["generate_leaves"] == 1 and branches.enable_leaves_only_on_vertical_branches == 0 then
        						table.insert(branches_leaves_blocks, {xr, yr, zr})
        						leaves_pr[to_id(xr, yr, zr)] = curr_length/branch_length
        					end
							if need_normal_vectors and _angle ~= nil then
								normal_vectors[to_id(curr_x + xi, curr_y, curr_z + zi)] = {dsin(_angle), 0, -dcos(_angle)}
							end
							if branches.bark_density > 0 and #branches.bark_blocks > 0 then
								if branches.gradient_mode == 1 then add_bark(xr, yr, zr, (curr_height/trunk_height + curr_length/branch_length * (1 - curr_height/trunk_height)) )
								else add_bark(xr, yr, zr, curr_length/branch_length ) end
							end
							solid_blocks[to_id(xr, yr, zr)] = true
                            table.insert(branches_blocks, {xr, yr, zr})
                        end
                        last_ci = ci
                        if n+1 > curr_width then break end
                        n = n+1
                    end
                    r = r+1
                end

				if #branches.outside_blocks > 0 then
					for ci = last_ci+1,#circle do
						if n <= curr_width then
							local xi, zi = circle[ci][1], circle[ci][2]
							local xr = math.floor(curr_x + xi * dcos(branch_curve_angle))
							local zr = math.floor(curr_z + xi * dsin(branch_curve_angle))
							local yr = curr_y + zi
							if is_in_trunk_dict[to_id(xr, yr, zr)] == nil and getBlock(xr, yr, zr) == blocks.air then
								set_block(xr, yr, zr, select_block(branches.outside_blocks, curr_height/branch_length))
								if branches["generate_leaves"] == 1 and branches.enable_leaves_only_on_vertical_branches == 0 then
									table.insert(branches_leaves_blocks, {xr, yr, zr})
									leaves_pr[to_id(xr, yr, zr)] = curr_length/branch_length
								end
								solid_blocks[to_id(xr, yr, zr)] = true
								table.insert(branches_blocks, {xr, yr, zr})
								n = n + 0.2
							end
						else break end
					end
				end
            end

			if branches.convexity == 2 or branches.convexity == 3 and math.random(1,2) == 1 then convexity = 2 end

			local function alg3(x0, y0, z0, length, angle, length_before)
				local algo3_cache = {}
				local curr_length_ = 0
				while curr_length_ <= length do
					local dl = curr_length_/length
					local phi =  dl * branch_curve/ 2 / 180 * math.pi
					local cx, cy, cz, temp_y = 0, 0, 0, 0
					if convexity == 1 then
						temp_y = length * (branch_algorithm(dl, branch_curve))
					else
						temp_y = length * (branch_algorithm(1, branch_curve) - branch_algorithm(1-dl, branch_curve))
					end
					cx = x0 + curr_length_ * math.cos(phi) * dcos(angle) / branches.compression + 0.5
					cz = z0 + curr_length_ * math.cos(phi) * dsin(angle) / branches.compression + 0.5
					cy = y0 + temp_y + 0.5
					local bx, by, bz = cx - math.floor(cx), cy - math.floor(cy), cz - math.floor(cz)
					local t_id = to_id(math.floor(cx), math.floor(cy), math.floor(cz))
					if algo3_cache[t_id] == nil then algo3_cache[t_id] = {{bx, by, bz, dl}, {bx, by, bz, dl}} end
					algo3_cache[t_id][2] = {bx, by, bz, dl}
					curr_length_ = curr_length_ + 0.025
				end
				local prev_vec, prev_dl = {0, 0, 0}, 0
				for k, v in pairs(algo3_cache) do
					local cords = from_id(k)
					local my, dl = (v[1][2] + v[2][2])/2, (v[1][4] + v[2][4])/2
					local vec = {v[2][1] - v[1][1], v[2][2] - v[1][2], v[2][3] - v[1][3]}
					local tga = (v[2][2] - v[1][2]) / ((v[2][1] - v[1][1])^2 + (v[2][3] - v[1][3])^2)^0.5
					if vec[1] == 0 and vec[2] == 0 and vec[3] == 0 then
						vec = prev_vec
						dl = prev_dl
					end
					local tags = {}
					local tag_type = "bottom"
					local t = 4
					if math.abs(tga) <= 0.3 then
						if my >= 0.85 then
							t = 4
							tag_type = "top"
						elseif my >= 0.7 then
							t = 3
							tag_type = "top"
						elseif my >= 0.3  then
							if my > 0.52 then tag_type = "top" end
							if dl <= 0.45 then t = 1
							elseif dl <= 0.7 then t = 3
							else t = 4 end
						elseif my >= 0.15 then
							t = 3
						else
							t = 4
						end
					else
						if my >= 0.9 then
							t = 4
							tag_type = "top"
						elseif my >= 0.8 then
							t = 3
							tag_type = "top"
						elseif my >= 0.65  then
							t = 2
							tag_type = "top"
						elseif my >= 0.35 then
							t = 1
						elseif my >= 0.2 then
							t = 2
						elseif my >= 0.1 then
							t = 3
						else
							t = 4
						end
					end

					if tag_type == "top" then
						table.insert(tags, "up=true")
						table.insert(tags, "half=top")
						table.insert(tags, "type=top")
					end
					if math.abs(vec[1]) >= math.abs(vec[3]) then
						if tag_type == "bottom" then
							if vec[1] > 0 then table.insert(tags, "facing=east")
							else table.insert(tags, "facing=west") end
						else
							if vec[1] > 0 then table.insert(tags, "facing=west")
							else table.insert(tags, "facing=east") end
						end
					else
						if tag_type == "bottom" then
							if vec[3] > 0 then table.insert(tags, "facing=south")
							else table.insert(tags, "facing=north") end
						else
							if vec[3] > 0 then table.insert(tags, "facing=north")
							else table.insert(tags, "facing=south") end
						end
					end
					if is_in_trunk_dict[k] == nil and getBlock(cords[1], cords[2], cords[3]) == blocks.air then
						if branches.gradient_mode == 1 then
							set_block(cords[1], cords[2], cords[3], select_block(branches.blocks[t], curr_height/trunk_height + (dl * length + length_before)/(length_before + length) * (1 - curr_height/trunk_height)), tags)
						else
							set_block(cords[1], cords[2], cords[3], select_block(branches.blocks[t], dl), tags)
						end

						if branches["generate_leaves"] == 1 and branches.enable_leaves_only_on_vertical_branches == 0 then
							table.insert(branches_leaves_blocks, cords)
							leaves_pr[k] = dl
						end
						if branches.bark_density > 0 and #branches.bark_blocks > 0  then
							add_bark(cords[1], cords[2], cords[3], dl)
						end
						solid_blocks[k] = true
						table.insert(branches_blocks, cords)
						table.insert(curr_branch_main_blocks, {cords[1], cords[2], cords[3], dl*length})
						--algo3_cache[k] = {branches.blocks[t], tags}
					end
					prev_vec = vec
					prev_dl = dl
				end
			end

			local curr_length = 0
			local convexity = 1
			local prev_y = 0


			if branches.algorithm == 3 then
				alg3(trunk_x, trunk_y, trunk_z, branch_length, branch_curve_angle, 0)
			else
				curr_length = 1
				while curr_length <= branch_length do
					local dl = curr_length/branch_length
					local phi =  dl * branch_curve/ 2 / 180 * math.pi

					local temp_y = 0
					if convexity == 1 then
						temp_y = math.floor(branch_length* (branch_algorithm(dl, branch_curve)))
					else
						temp_y =  math.floor(branch_length* (branch_algorithm(1, branch_curve) - branch_algorithm(1-dl, branch_curve)))
					end
					curr_x = trunk_x + math.floor(curr_length * math.cos(phi) * dcos(branch_curve_angle) / branches.compression)
					curr_z = trunk_z + math.floor(curr_length * math.cos(phi) * dsin(branch_curve_angle) / branches.compression)

					if temp_y > 0 then
						while temp_y > prev_y + 1  do
							prev_y = prev_y + 1
							curr_y = prev_y + trunk_y
							one_block_generate(curr_length, branch_curve_angle)
						end
					else
						while temp_y < prev_y - 1  do
							prev_y = prev_y - 1
							curr_y = prev_y + trunk_y
								one_block_generate(curr_length, branch_curve_angle)
							end
					end
						curr_y = temp_y + trunk_y
					one_block_generate(curr_length, branch_curve_angle)
					curr_length = curr_length + 0.25
				end
			end

            branches_start_count[iii] = branches_start_count[iii] - 1
            local branching_count = math.random(branches.min_branching_count, branches.max_branching_count)
            local vertical_count = math.random(branches.min_vertical_branches_count_per_branch, branches.max_vertical_branches_count_per_branch)
			if curr_branch_main_blocks ~= nil then
		        for i = 1, branching_count do
		            local curr_branch_main_block = curr_branch_main_blocks[math.random(1, #curr_branch_main_blocks)]
		            local curr_branching_length = math.random(math.ceil(branches.min_branching_length_coef*(branch_length-curr_branch_main_block[4])), math.ceil(branches.max_branching_length_coef*(branch_length-curr_branch_main_block[4])))
		            curr_x = curr_branch_main_block[1]
		            curr_y = curr_branch_main_block[2]
					curr_z = curr_branch_main_block[3]
		            local prev_y = 0
		            local branching_curve_angle = branch_curve_angle + math.random(-120, 120)
					if branches.algorithm == 3 then
						alg3(curr_x, curr_y, curr_z, curr_branching_length, branching_curve_angle, branch_length)
					else
						for dl = 1, curr_branching_length do
							local phi =  dl * branch_curve/ 2 / 180 * math.pi
							curr_x = curr_branch_main_block[1] + math.floor(dl * math.cos(phi) * dcos(branching_curve_angle) / branches.compression)
							curr_z = curr_branch_main_block[3] + math.floor(dl * math.cos(phi) * dsin(branching_curve_angle) / branches.compression)
							local temp_y = 0
							local ddl = (curr_branch_main_block[4]+dl)/branch_length
							if convexity == 1 then
								temp_y = math.floor(branch_length * branch_algorithm(ddl, branch_curve))
							else
								temp_y = math.floor(branch_length * (branch_algorithm(1, branch_curve) - branch_algorithm(1-ddl, branch_curve)))
							end
							curr_y = temp_y + curr_branch_main_block[2]
							if temp_y > 0 then
								while temp_y > prev_y + 1  do
									prev_y = prev_y + 1
									curr_y = prev_y + curr_branch_main_block[2]
									one_block_generate(dl/curr_branching_length * (branch_length - curr_branch_main_block[4]) + curr_branch_main_block[4], branching_curve_angle)
								end
							else
								while temp_y < prev_y - 1  do
									prev_y = prev_y - 1
									curr_y = prev_y + curr_branch_main_block[2]
									one_block_generate(dl/curr_branching_length * (branch_length - curr_branch_main_block[4]) + curr_branch_main_block[4], branching_curve_angle)
								end
							end
							one_block_generate(dl/curr_branching_length * (branch_length - curr_branch_main_block[4]) + curr_branch_main_block[4], branching_curve_angle)
						end
					end
	            end

	            for i = 1, vertical_count do
					if #curr_branch_main_blocks == 0 then break end
	                local curr_branch_main_block = curr_branch_main_blocks[math.random(1, #curr_branch_main_blocks)]
					while curr_branch_main_block[4] / branch_length < 0.2 do
						curr_branch_main_block = curr_branch_main_blocks[math.random(1, #curr_branch_main_blocks)]
					end
	                curr_x = curr_branch_main_block[1]
	                curr_y = curr_branch_main_block[2]
	                curr_z = curr_branch_main_block[3]
	                local vertical_branch_length = math.random(branches.min_vertical_branches_length, branches.max_vertical_branches_length)
	                for j = 1, vertical_branch_length do
	                    curr_y = curr_y + 1
                        if is_in_trunk_dict[to_id(curr_x, curr_y, curr_z)] == nil and getBlock(curr_x, curr_y, curr_z) == blocks.air then
						set_block(curr_x, curr_y, curr_z, select_block(branches.vertical_branches_blocks, j/vertical_branch_length))
            				if branches["generate_leaves"] == 1 then
            					table.insert(branches_leaves_blocks, {curr_x, curr_y, curr_z})
            					leaves_pr[to_id(curr_x, curr_y, curr_z)] = (j + branch_length) / (branch_length + vertical_branch_length)
            				end
							solid_blocks[to_id(curr_x, curr_y, curr_z)] = true
                            table.insert(branches_blocks, {curr_x, curr_y, curr_z})
                        end
	                end
	           	end
            end
	    end
	end

	for i = 1, #bark_blocks_temp do
		curr_x, curr_y, curr_z = bark_blocks_temp[i][1], bark_blocks_temp[i][2], bark_blocks_temp[i][3]
		if solid_blocks[to_id(curr_x, curr_y, curr_z)] == nil and not isSolid(getBlock(curr_x, curr_y, curr_z)) then
			set_block(curr_x, curr_y, curr_z, select_block(branches.bark_blocks, bark_blocks_temp[i][4]))
		end
	end
end

local function generate_leaves()
	local function _set_block(x0, y0, z0, blocks, d)
		set_block(x0, y0, z0, select_block(blocks, d))
	end
    local function run_leaves_algorithm(curr_x, curr_y, curr_z, dx, dy, dz, width, real_leaves_blocks, blocks_, density)
				local temp_id = to_id(curr_x + dx, curr_y + dy, curr_z + dz)
				local dh = (curr_y + dy - leaves_min_height) / (leaves_max_height - leaves_min_height)
				if leaves.algorithm == 1 then
	                if math.random(1, 100) <= density then
						real_leaves_blocks[temp_id] = true
			            _set_block(curr_x + dx, curr_y + dy, curr_z + dz, blocks_, dh)
	                end
				elseif leaves.algorithm == 2 then
					local cb = 2
					if math.abs(dx) + math.abs(dy) + math.abs(dz) <= 2 then cb = 1/5
					elseif real_leaves_blocks[to_id(curr_x+dx+1,curr_y+dy,curr_z+dz)] or  real_leaves_blocks[to_id(curr_x+dx-1,curr_y+dy,curr_z+dz)] or  real_leaves_blocks[to_id(curr_x+dx,curr_y+dy+1,curr_z+dz)]
						 or  real_leaves_blocks[to_id(curr_x+dx,curr_y+dy-1,curr_z+dz)]  or  real_leaves_blocks[to_id(curr_x+dx,curr_y+dy,curr_z+dz+1)] or  real_leaves_blocks[to_id(curr_x+dx,curr_y+dy,curr_z+dz-1)] then cb = 1/2.5 end
	                if math.random(1, 100) <= (density/100)^cb*100  then
						real_leaves_blocks[temp_id] = true
			            _set_block(curr_x + dx, curr_y + dy, curr_z + dz, blocks_, dh)
					end
				elseif leaves.algorithm == 3 then
					if math.random(1, 100) <= (density/100) ^ (math.max(1, (dx^2 + dy^2 + dz^2)) / width^2 * (1 - density/100) * 3) * 100  then
						real_leaves_blocks[temp_id] = true
			            _set_block(curr_x + dx, curr_y + dy, curr_z + dz, blocks_, dh)
					end
				elseif leaves.algorithm == 4 then
					local cb = 0
					if real_leaves_blocks[to_id(curr_x+dx+1,curr_y+dy,curr_z+dz)] then cb = cb + 1 end
					if real_leaves_blocks[to_id(curr_x+dx-1,curr_y+dy,curr_z+dz)] then cb = cb + 1 end
					if real_leaves_blocks[to_id(curr_x+dx,curr_y+dy+1,curr_z+dz)] then cb = cb + 1 end
					if real_leaves_blocks[to_id(curr_x+dx,curr_y+dy-1,curr_z+dz)] then cb = cb + 1 end
					if real_leaves_blocks[to_id(curr_x+dx,curr_y+dy,curr_z+dz+1)] then cb = cb + 1 end
					if real_leaves_blocks[to_id(curr_x+dx,curr_y+dy,curr_z+dz-1)] then cb = cb + 1 end

                    local c1 = 1
			        local c2 = 1
                    if leaves["compression"] < 0 then c1 = -leaves["compression"]
			        else c2 = leaves["compression"] end

					local chance = 0
					if cb==2 or cb==3 then chance = 20 end
					chance = rel_sum(chance, (((c1*dx)^2 + (c2*dy)^2 + (c1*dz)^2) / width^2)^0.5 * 5, 100)
					chance = rel_sum(chance, (density/100)^3*100, 100)

					if math.random(0, 100) <= chance  then
						real_leaves_blocks[temp_id] = true
			            _set_block(curr_x + dx, curr_y + dy, curr_z + dz, blocks_, dh)
					end
				elseif leaves.algorithm == 5 then
					local cb = 0
					if real_leaves_blocks[to_id(curr_x+dx+1,curr_y+dy,curr_z+dz)] then cb = cb + 1 end
					if real_leaves_blocks[to_id(curr_x+dx-1,curr_y+dy,curr_z+dz)] then cb = cb + 1 end
					if real_leaves_blocks[to_id(curr_x+dx,curr_y+dy+1,curr_z+dz)] then cb = cb + 1 end
					if real_leaves_blocks[to_id(curr_x+dx,curr_y+dy-1,curr_z+dz)] then cb = cb + 1 end
					if real_leaves_blocks[to_id(curr_x+dx,curr_y+dy,curr_z+dz+1)] then cb = cb + 1 end
					if real_leaves_blocks[to_id(curr_x+dx,curr_y+dy,curr_z+dz-1)] then cb = cb + 1 end

                    local c1 = 1
			        local c2 = 1
                    if leaves["compression"] < 0 then c1 = -leaves["compression"]
			        else c2 = leaves["compression"] end

					local chance = 0
					if cb==2 or cb==3 then chance = 20 end
					chance = rel_sum(chance, 5 - (((c1*dx)^2 + (c2*dy)^2 + (c1*dz)^2) / width^2)^0.5 * 5, 100)
					chance = rel_sum(chance, (density/100)^3*100, 100)

					if math.random(0, 100) <= chance  then
						real_leaves_blocks[temp_id] = true
			            _set_block(curr_x + dx, curr_y + dy, curr_z + dz, blocks_, dh)
					end
				elseif leaves.algorithm == 6 then
					local temp_id = to_id(curr_x + dx, curr_y + dy, curr_z + dz)
					if alg6[temp_id] == nil then alg6[temp_id] = {0, 0, dh} end
					alg6[temp_id][1] = alg6[temp_id][1] + (dx^2 + dy^2 + dz^2)/width^2 - 0.3
					alg6[temp_id][2] = alg6[temp_id][2] + 1
				elseif leaves.algorithm == 7 then
					local rels = {{0, 1, 0}, {0, -1, 0}}
					if blocks_ == leaves.blocks then
						for wx = 0, leaves.algo7_width do
							for wz = 0, leaves.algo7_width - wx do
								if wx > 0 or wz > 0 then
									table.insert(rels, {wx, 1, wz})
									table.insert(rels, {wx, 1, -wz})
									table.insert(rels, {-wx, 1, wz})
									table.insert(rels, {-wx, 1, -wz})
								end
							end
						end
					else
						for wx = 0, leaves.algo7_width + 1 do
							for wz = 0, leaves.algo7_width + 1 - wx do
								if wx > 0 or wz > 0 then
									table.insert(rels, {wx, 1, wz})
									table.insert(rels, {wx, 1, -wz})
									table.insert(rels, {-wx, 1, wz})
									table.insert(rels, {-wx, 1, -wz})
								end
							end
						end
					end
					for _, rel in ipairs(rels) do
						dx, dy, dz = rel[1], rel[2], rel[3]
						local ddy = 0
						while ddy < width and real_leaves_blocks[to_id(curr_x + dx, curr_y + dy - ddy, curr_z + dz)] == nil and getBlock(curr_x + dx, curr_y + dy - ddy, curr_z + dz) == blocks.air and solid_blocks[to_id(curr_x + dx, curr_y + dy - ddy, curr_z + dz)] == nil and curr_y + dy - ddy - y >= leaves.min_height
						and (dy - ddy - math.random(-0.5,0.5) >= leaves["start_y"]) and (dy - ddy + math.random(-0.5,0.5) <= leaves["end_y"]) do

							if math.random(1, 100) <= density then
								real_leaves_blocks[to_id(curr_x + dx, curr_y + dy - ddy, curr_z + dz)] = true
								--_set_block(curr_x + dx, curr_y + dy - ddy, curr_z + dz, blocks_, (ddy - dy) / (width + 1))
								_set_block(curr_x + dx, curr_y + dy - ddy, curr_z + dz, blocks_, dh)
							end
							ddy = ddy + 1
						end
					end
				elseif leaves.algorithm == 8000 then -- UNUSED
					dx, dy, dz = 0, 0, 0
					local float_dx, float_dy, float_dz = 0, 0, 0
					local branch_id = to_id(curr_x, curr_y, curr_z)
					if normal_vectors[branch_id] == nil then return end
					local c, prev_dy = 0, 0


					while c < width do

					for rdy = math.max(prev_dy, dy), math.min(prev_dy, dy), -1 do
							if math.random(1, 100) <= density then
								if  real_leaves_blocks[to_id(curr_x + dx, curr_y + dy, curr_z + dz)] == nil and getBlock(curr_x + dx, curr_y + dy , curr_z + dz) == blocks.air and solid_blocks[to_id(curr_x + dx, curr_y + dy, curr_z + dz)] == nil and curr_y + dy - y >= leaves.min_height
							and (dy - math.random(-0.5,0.5) >= leaves["start_y"]) and (dy + math.random(-0.5,0.5) <= leaves["end_y"]) then
									real_leaves_blocks[to_id(curr_x + dx, curr_y + dy - rdy, curr_z + dz)] = true
									_set_block(curr_x + dx, curr_y + rdy, curr_z + dz, blocks_, c / width)
								end
							end
						end
					prev_dy = dy
					print(float_dy)
					dx, dy, dz = round(float_dx), round(float_dy), round(float_dz)
					c = c + 1
					float_dx = float_dx + normal_vectors[branch_id][1]
					float_dz = float_dz + normal_vectors[branch_id][3]
					float_dy = ((1/(width+2))*c^2 - (1/(width+2))*c^2.2) * width / 3
					end
				elseif leaves.algorithm == 8 then
					local spawn_count = math.random(leaves.algo8_count[1], leaves.algo8_count[2])
					local delta = math.random(0, 360)
					local prev_dy = 0
					for i = 1, spawn_count  do
						local angle = 360 / spawn_count * (i-1) + delta
						local tilt = math.random(leaves.algo8_tilt_coef[1], leaves.algo8_tilt_coef[2])
						for j = 1, width do
							local c = j / width
							dx = round(j * dsin(angle))
							dz = round(j * dcos(angle))
							local dy0 = round(((1.2 * c)^ 2 - (1.2 * c) ^ 2.2) * 50 * tilt)

							for dy = math.min(prev_dy, dy0), math.max(prev_dy, dy0) do
								if math.random(1, 100) <= density then
									if  real_leaves_blocks[to_id(curr_x + dx, curr_y + dy, curr_z + dz)] == nil and getBlock(curr_x + dx, curr_y + dy , curr_z + dz) == blocks.air and solid_blocks[to_id(curr_x + dx, curr_y + dy, curr_z + dz)] == nil and curr_y + dy - y >= leaves.min_height
								and (dy - math.random(-0.5,0.5) >= leaves["start_y"]) and (dy + math.random(-0.5,0.5) <= leaves["end_y"]) then
										real_leaves_blocks[to_id(curr_x + dx, curr_y + dy, curr_z + dz)] = true
										--_set_block(curr_x + dx, curr_y + dy, curr_z + dz, blocks_, j / width)
										_set_block(curr_x + dx, curr_y + dy, curr_z + dz, blocks_, dh)
									end
								end
							end
							prev_dy = dy0
						end
					end
				end
			end


	local leaves_loc = {}

    if trunk.generate_leaves == 1 then
        for _, block in ipairs(trunk_leaves_blocks) do
            table.insert(leaves_loc, block)
        end
    end


	if branches.generate_leaves == 1 then
        for _, block in ipairs(branches_leaves_blocks) do
            table.insert(leaves_loc, block)
        end
    end

    local maxdist = 0
    for _, i in ipairs(leaves_loc) do
       local curr_x, curr_y, curr_z = i[1], i[2], i[3]
       maxdist = math.max(maxdist, math.abs(curr_x-x) +math.abs(curr_y-y) + math.abs(curr_z-z))
    end

    for _, i in ipairs(leaves_loc) do
		local curr_x, curr_y, curr_z = i[1], i[2], i[3]
		local c1 = 1
		local c2 = 1
		if leaves["compression"] < 0 then c1 = -leaves["compression"]
		else c2 = leaves["compression"] end
		local dist = math.abs(curr_x-x) + math.abs(curr_y-y) + math.abs(curr_z-z)
		local width = ceil((leaves.max_width-leaves.min_width)*(maxdist-dist)/maxdist) + leaves.min_width
   		leaves_max_height = math.max(leaves_max_height, curr_y + ceil(width/c2) + 1)
		leaves_min_height = math.min(leaves_min_height, curr_y + math.floor(-width/c2) - 1)
	end

	leaves_min_height = math.max(leaves_min_height, leaves.min_height)

    for _, i in ipairs(leaves_loc) do
        local curr_x, curr_y, curr_z = i[1], i[2], i[3]
        local dist = math.abs(curr_x-x) + math.abs(curr_y-y) + math.abs(curr_z-z)
        local width = ceil((leaves.max_width-leaves.min_width)*(maxdist-dist)/maxdist) + leaves.min_width
        local fl = width_sphere[width] ~= nil

        if not fl and leaves.algorithm ~= 7 and leaves.algorithm ~= 8 then
            local t = {}
			local t2 = {}
           	local c1 = 1
			local c2 = 1
			if leaves["compression"] < 0 then c1 = -leaves["compression"]
			else c2 = leaves["compression"] end
            for dy = math.floor(-width/c2), ceil(width/c2) do
                for dx = math.floor(-width/c1), ceil(width/c1) do
                    for dz = math.floor(-width/c1), ceil(width/c1) do
                        if (c1*dx)^2 + (c2*dy)^2 + (c1*dz)^2 <= width^2 then -- and width >= 0 and (((c1*dx)^2 + (c2*dy)^2 + (c1*dz)^2)/(width^2))^0.5 >= leaves["inner_sphere%"]/100  then
                            table.insert(t, {dx, dy, dz})
						elseif (c1*dx - 0.5 * num_sign(dx) )^2 + (c2*dy - 0.5 * num_sign(dy))^2 + (c1*dz - 0.5 * num_sign(dz))^2 <= width^2 then
                            table.insert(t2, {dx, dy, dz})
                        end
                    end
                end
            end
            width_sphere[width] = t
			outside_width_sphere[width] = t2
		end


        if #leaves.blocks > 0 and leaves.density > 0 then

			if math.random(0, 100) >= leaves.spawn_density then goto continue2 end

            if leaves["algorithm"] == 6 then
                alg6 = {}
                indx = {}
            end

			if leaves.algorithm == 7 or leaves.algorithm == 8000 or leaves.algorithm == 8 then
				local temp_id = to_id(curr_x, curr_y, curr_z)
				if leaves_pr[temp_id] == nil or leaves_pr[temp_id] <  leaves["start_x%"] /100 then goto continue2 end
				solid_blocks[temp_id] = true
				run_leaves_algorithm(curr_x,curr_y, curr_z, 0, 0, 0, width/math.abs(leaves.compression), real_leaves_blocks, leaves.blocks, leaves.density)
				goto continue2
			end


            for _, coord in ipairs(width_sphere[width]) do
    			if _%10 > leaves["quality"] then goto continue end
                local dx, dy, dz = coord[1], coord[2], coord[3]
    			local temp_id = to_id(curr_x + dx, curr_y + dy, curr_z + dz)

                local is_in_leaves = false
                if solid_blocks[temp_id] ~= nil then is_in_leaves = true end
    			if leaves_pr[to_id(curr_x, curr_y, curr_z)] <  leaves["start_x%"] /100 or not (dy - math.random(-0.5,0.5) >= leaves["start_y"]) or not (dy + math.random(-0.5,0.5) <= leaves["end_y"]) then goto continue end
    			solid_blocks[temp_id] = true

    			if leaves["algorithm"] == 6 then
    			    indx[temp_id] = {curr_x + dx, curr_y + dy, curr_z + dz}
    			end

                if getBlock(curr_x + dx, curr_y + dy, curr_z + dz) == blocks.air and not is_in_leaves and curr_y + dy - y>= leaves.min_height then
    				run_leaves_algorithm(curr_x,curr_y,curr_z,dx,dy,dz,width/math.abs(leaves.compression),real_leaves_blocks,leaves.blocks,leaves.density)
    	        end
    			::continue::
    		end

    		if leaves["algorithm"] == 6 then
    			for id, vals in pairs(alg6) do
    			    local val = vals[1]*leaves.density/100/vals[2]
            		if math.random(0,100) <= val*100 then
            		    local xyz = indx[id]
    		            _set_block(xyz[1], xyz[2], xyz[3], leaves.blocks, vals[3])
            		end
            	end
            end
        end

		::continue2::

		if #leaves.outside_blocks > 0 and leaves.outside_density > 0 then

			if math.random(0, 100) >= leaves.spawn_density then goto continue3 end

		    if leaves["algorithm"] == 6 then
                alg6 = {}
                indx = {}
            end

			if leaves.algorithm == 7 or leaves.algorithm == 8000 or leaves.algorithm == 8 then
				local temp_id = to_id(curr_x, curr_y, curr_z)
				if leaves_pr[temp_id] <  leaves["start_x%"] /100 then goto continue3 end
				solid_blocks[temp_id] = true
				run_leaves_algorithm(curr_x,curr_y,curr_z,0,0,0,width/math.abs(leaves.compression),real_leaves_blocks,leaves.outside_blocks,leaves.outside_density)
				goto continue3
			end

			for _, coord in ipairs(outside_width_sphere[width]) do
				if _%10 > leaves["quality"] then goto continue end
	            local dx, dy, dz = coord[1], coord[2], coord[3]
				local temp_id = to_id(curr_x + dx, curr_y + dy, curr_z + dz)
	            local is_in_leaves = false
	            if outside_leaves_blocks[temp_id] ~= nil or solid_blocks[temp_id] ~= nil then is_in_leaves = true end
				if leaves_pr[to_id(curr_x, curr_y, curr_z)] <  leaves["start_x%"] /100 or not (dy - math.random(-0.5,0.5) >= leaves["start_y"]) or not (dy + math.random(-0.5,0.5) <= leaves["end_y"]) then goto continue end
				outside_leaves_blocks[temp_id] = true

    			if leaves["algorithm"] == 6 then
    			    indx[temp_id] = {curr_x + dx, curr_y + dy, curr_z + dz}
    			end

	            if getBlock(curr_x + dx, curr_y + dy, curr_z + dz) == blocks.air and not is_in_leaves and curr_y + dy - y>= leaves.min_height then
					run_leaves_algorithm(curr_x,curr_y,curr_z,dx,dy,dz,width/math.abs(leaves.compression),real_outside_leaves_blocks,leaves.outside_blocks,leaves.outside_density)
		        end
				::continue::
			end

    		if leaves["algorithm"] == 6 then
    			for id, vals in pairs(alg6) do
    			    local val = vals[1]*leaves.outside_density/100/vals[2]
            		if math.random(0,100) <= val*100 then
            		    local xyz = indx[id]
    		            _set_block(xyz[1], xyz[2], xyz[3], leaves.outside_blocks, vals[3])
            		end
            	end
            end
	    end
		::continue3::
	end
end

local function run_safe(name, fn)
    local ok, err = pcall(fn)
    if not ok then
        print("ERROR in " .. name .. ": " .. tostring(err):gsub("\n", "   "))
    end
end

run_safe("trunk", generate_trunk)
run_safe("branches", generate_branches)
run_safe("leaves", generate_leaves)

local trunk_blocks_dict = {}
local branches_blocks_dict = {}
if oriented_blocks ~= nil then
	for _, v in pairs(trunk_blocks) do
		trunk_blocks_dict[to_id(v[1], v[2], v[3])] = true
	end
	for _, v in pairs(branches_blocks) do
		branches_blocks_dict[to_id(v[1], v[2], v[3])] = true
	end
end

for _, v in pairs(blocks_to_orient) do
	local x, y, z = v[1], v[2], v[3]
	local tags = {}
	local up = false

	if trunk_blocks_dict[to_id(x, y+1, z)] ~= nil or branches_blocks_dict[to_id(x, y+1, z)] ~= nil or real_leaves_blocks[to_id(x, y+1, z)] ~= nil then
		up = true
		table.insert(tags, "up=true")
		if trunk_blocks_dict[to_id(x, y-1, z)] ~= nil or branches_blocks_dict[to_id(x, y-1, z)] ~= nil or real_leaves_blocks[to_id(x, y-1, z)] ~= nil then
			if math.random(0.0, 1.0) > 0.5 then
				table.insert(tags, "type=top")
				table.insert(tags, "half=top")
			end
		else
				table.insert(tags, "type=top")
				table.insert(tags, "half=top")
		end
	end
	if trunk_blocks_dict[to_id(x+1, y, z)] ~= nil or branches_blocks_dict[to_id(x+1, y, z)] ~= nil or real_leaves_blocks[to_id(x+1, y, z)] ~= nil then
		if isBlockTagged(v[4], "stairs") then table.insert(tags, "facing=east")
		else table.insert(tags, "facing=west") end
		table.insert(tags, "open=true")
		if getBlockProperty(v[4], "east") == "none" then
			if up then
				table.insert(tags, "east=tall")
			else
				table.insert(tags, "east=low")
			end
		else
			table.insert(tags, "east=true")
		end
	end
	if trunk_blocks_dict[to_id(x-1, y, z)] ~= nil or branches_blocks_dict[to_id(x-1, y, z)] ~= nil or real_leaves_blocks[to_id(x-1, y, z)] ~= nil then
		if isBlockTagged(v[4], "stairs") then table.insert(tags, "facing=west")
		else table.insert(tags, "facing=east") end
		table.insert(tags, "open=true")
		if getBlockProperty(v[4], "west") == "none" then
			if up then
				table.insert(tags, "west=tall")
			else
				table.insert(tags, "west=low")
			end
		else
			table.insert(tags, "west=true")
		end
 	end
	if trunk_blocks_dict[to_id(x, y, z+1)] ~= nil or branches_blocks_dict[to_id(x, y, z+1)] ~= nil or real_leaves_blocks[to_id(x, y, z+1)] ~= nil then
		if isBlockTagged(v[4], "stairs") then table.insert(tags, "facing=south")
		else table.insert(tags, "facing=north") end
		table.insert(tags, "open=true")
		if getBlockProperty(v[4], "south") == "none" then
			if up then
				table.insert(tags, "south=tall")
			else
				table.insert(tags, "south=low")
			end
		else
			table.insert(tags, "south=true")
		end
	 end
	if trunk_blocks_dict[to_id(x, y, z-1)] ~= nil or branches_blocks_dict[to_id(x, y, z-1)] ~= nil or real_leaves_blocks[to_id(x, y, z-1)] ~= nil then
		if isBlockTagged(v[4], "stairs") then table.insert(tags, "facing=north")
		else table.insert(tags, "facing=south") end
		table.insert(tags, "open=true")
		if getBlockProperty(v[4], "north") == "none" then
			if up then
				table.insert(tags, "north=tall")
			else
				table.insert(tags, "north=low")
			end
		else
			table.insert(tags, "north=true")
		end
	end
	shuffle(tags)
	setBlock(x, y, z, withBlockProperty(v[4], table.unpack(tags)))
end

return nil
