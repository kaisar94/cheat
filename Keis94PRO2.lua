local function collectData()
    local entries = {}
    
    local function add(inst, prop, getter, setter, category, typeName)
        local ok, val = pcall(getter)
        if ok then
            table.insert(entries, {
                inst = inst,
                prop = prop,
                getter = getter,
                setter = setter,
                category = category,
                typeName = typeName,
                hash = inst:GetFullName() .. "." .. prop,
            })
        end
    end
    
    -- ValueBase (все .Value)
    for _, root in ipairs({workspace, RS, LP}) do
        local ok, desc = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, obj in ipairs(desc) do
                if obj:IsA("ValueBase") then
                    local t = "string"
                    if obj:IsA("IntValue") or obj:IsA("NumberValue") then t = "number"
                    elseif obj:IsA("BoolValue") then t = "bool" end
                    add(obj, "Value", function() return obj.Value end,
                        function(v)
                            if t == "number" then obj.Value = tonumber(v) or 0
                            elseif t == "bool" then obj.Value = (tostring(v):lower() == "true")
                            else obj.Value = tostring(v) end
                        end, "Value", t)
                end
            end
        end
    end
    
    -- Humanoid
    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            add(hum, "WalkSpeed", function() return hum.WalkSpeed end,
                function(v) hum.WalkSpeed = tonumber(v) or 16 end, "Humanoid", "number")
            add(hum, "JumpPower", function() return hum.JumpPower end,
                function(v) hum.JumpPower = tonumber(v) or 50 end, "Humanoid", "number")
            add(hum, "Health", function() return hum.Health end,
                function(v) hum.Health = tonumber(v) or 0 end, "Humanoid", "number")
            add(hum, "MaxHealth", function() return hum.MaxHealth end,
                function(v) hum.MaxHealth = tonumber(v) or 100 end, "Humanoid", "number")
            add(hum, "HipHeight", function() return hum.HipHeight end,
                function(v) hum.HipHeight = tonumber(v) or 0 end, "Humanoid", "number")
        end
        
        -- Parts
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                add(part, "Transparency", function() return part.Transparency end,
                    function(v) part.Transparency = tonumber(v) or 0 end, "Parts", "number")
                add(part, "Reflectance", function() return part.Reflectance end,
                    function(v) part.Reflectance = tonumber(v) or 0 end, "Parts", "number")
                add(part, "CanCollide", function() return part.CanCollide end,
                    function(v) part.CanCollide = (tostring(v):lower() == "true") end, "Parts", "bool")
                add(part, "Anchored", function() return part.Anchored end,
                    function(v) part.Anchored = (tostring(v):lower() == "true") end, "Parts", "bool")
            end
        end
    end
    
    -- Camera
    local cam = workspace.CurrentCamera
    if cam then
        add(cam, "FieldOfView", function() return cam.FieldOfView end,
            function(v) cam.FieldOfView = tonumber(v) or 70 end, "Camera", "number")
    end
    
    -- Lighting
    local lighting = game:GetService("Lighting")
    add(lighting, "Brightness", function() return lighting.Brightness end,
        function(v) lighting.Brightness = tonumber(v) or 2 end, "Lighting", "number")
    add(lighting, "ClockTime", function() return lighting.ClockTime end,
        function(v) lighting.ClockTime = tonumber(v) or 14 end, "Lighting", "number")
    add(lighting, "FogEnd", function() return lighting.FogEnd end,
        function(v) lighting.FogEnd = tonumber(v) or 100000 end, "Lighting", "number")
    add(lighting, "Ambient", function() return tostring(lighting.Ambient) end,
        function(v) end, "Lighting", "color")
    
    return entries
end
