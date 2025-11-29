
dry_run = true

function natural(x)
  return math.max(math.floor(x), 1)
end

for _, arg in ipairs({...}) do
    if arg == '-f' or arg == '--fix' then
        dry_run = false
    else
        qerror('unrecognized argument: ' .. arg)
    end
end

local found = 0
for _,u in pairs(df.global.world.units.active) do
    local uinfo = u.body.size_info
    if dfhack.units.isActive(u) and uinfo.size_cur < 1 then
        found = found + 1
        local uraw = df.creature_raw.find(u.race)
        local uage = dfhack.units.getAge(u) * 336 -- age in days
        local si,sf = 1,1
        local ti,tf = 1,0
        local craw = uraw.caste[u.caste]
        for i,s in pairs(craw.body_size) do
          local t = craw.body_size_day[i]
          if (t > uage) then
            tf,sf = t,s
            break
          end
          ti,si = t,s
        end
        local usize = si
        if tf > ti then
          local x = (uage - ti) / (tf - ti)
          usize = si + ((sf-si)*x)
        end
        usize = usize * u.appearance.size_modifier / 100
        local csize = usize -- TODO
        -- https://discord.com/channels/329272032778780672/1049402643342168114/1443405514447786217
        -- Putnam — 26/11/2025, 16:58
        -- size_base includes appearance modifiers
        -- size_cur is size_base plus modifiers for fat and muscle
        print(('%s unit %d: %s (%s) age: %.2f size: %d -> %.2f'):format(
            dry_run and 'found' or 'fixing',
            u.id,
            dfhack.df2console(dfhack.units.getReadableName(u)),
            uraw.name[0],
            uage / 336,
            uinfo.size_base,
            usize
        ))
        if not dry_run then
          uinfo.size_base = natural(usize)
          uinfo.length_base = natural(usize ^ (1/3))
          uinfo.area_base = natural(usize ^ (2/3))
          uinfo.size_cur = natural(csize)
          uinfo.length_cur = natural(csize ^ (1/3))
          uinfo.area_cur = natural(csize ^ (2/3))
        end
    end
end

print(('%s %d invalid unit sizes'):format(
    dry_run and 'found' or 'fixed', found))
