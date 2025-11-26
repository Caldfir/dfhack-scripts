
dry_run = true

for _,u in pairs(df.global.world.units.active) do
    local uinfo = u.body.size_info
    if dfhack.units.isActive(u) then --and uinfo.size_cur < 0 then
        local uraw = df.creature_raw.find(u.race)
        local uage = dfhack.units.getAge(u) * 336 -- age in days
        print(('%s unit %d: %s (%s) age: %f size: %d'):format(
            dry_run and 'Found' or 'Fixing',
            u.id,
            dfhack.df2console(dfhack.units.getReadableName(u)),
            uraw.name[0],
            uage,
            uinfo.size_cur
        ))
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
        print(('day %f size %f'):format(uage, usize))
    end
end

-- dfhack.units.isAlive(unit)
-- dfhack.units.getPhysicalAttrValue(unit, attr_type)
-- dfhack.units.getCasteRaw(unit)
