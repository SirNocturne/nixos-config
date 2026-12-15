-- Loads Lua files from two places, each in sorted order:
--   1. Hypr.generated  what Nix writes for this machine (monitors, programs, ...)
--   2. Hypr.root/modules  the files you edit
-- Files whose name starts with _ are skipped. Subdirectories are searched, and
-- modules/hosts/<hostname>.lua is only loaded on that host. A failing file is reported
-- with a notification and the rest still load.

local function lua_files(dir)
  local files = {}
  local p = io.popen('find -L "' .. dir .. '" -type f -name "*.lua" 2>/dev/null | LC_ALL=C sort')
  if not p then
    return files
  end
  for path in p:lines() do
    files[#files + 1] = path
  end
  p:close()
  return files
end

local function wanted(path, dir)
  local relative = path:sub(#dir + 2)
  if relative:match("^_") or relative:match("/_") then
    return false
  end
  local host = relative:match("^hosts/([^/]+)%.lua$")
  return host == nil or host == Hypr.hostname
end

for _, dir in ipairs({ Hypr.generated, Hypr.root .. "/modules" }) do
  for _, path in ipairs(lua_files(dir)) do
    if wanted(path, dir) then
      local ok, err = pcall(dofile, path)
      if not ok then
        hl.notification.create({
          text = "autoload: " .. path .. "\n" .. tostring(err),
          timeout = 8000,
          icon = "warning",
        })
      end
    end
  end
end
