#!/usr/bin/lua
-- -*- coding: utf8 -*-
local bit
local ok, res = pcall(require, "bit")
local use_native_bit = false
if ok then
    bit = res
    use_native_bit = true
else
    bit = {}
    local function lshift(a, disp)
        if a < 0 then a = a + 4294967296 end
        if disp <= 0 then return a end
        if disp >= 32 then return 0 end
        return (a * (2^disp)) % 4294967296
    end
    
    local function rshift(a, disp)
        if a < 0 then a = a + 4294967296 end
        if disp <= 0 then return a end
        if disp >= 32 then return 0 end
        return math.floor(a / (2^disp)) % 4294967296
    end
    
    local function band2(a, b)
        if a < 0 then a = a + 4294967296 end
        if b < 0 then b = b + 4294967296 end
        local r = 0
        local p = 1
        while a > 0 and b > 0 do
            local ra = a % 2
            local rb = b % 2
            if ra == 1 and rb == 1 then
                r = r + p
            end
            a = (a - ra) / 2
            b = (b - rb) / 2
            p = p * 2
        end
        return r
    end
    
    local function band(...)
        local args = {...}
        local r = args[1] or 0
        for i = 2, #args do
            r = band2(r, args[i])
        end
        return r
    end
    
    local function bor2(a, b)
        if a < 0 then a = a + 4294967296 end
        if b < 0 then b = b + 4294967296 end
        local r = 0
        local p = 1
        while a > 0 or b > 0 do
            local ra = a % 2
            local rb = b % 2
            if ra == 1 or rb == 1 then
                r = r + p
            end
            a = (a - ra) / 2
            b = (b - rb) / 2
            p = p * 2
        end
        return r
    end
    
    local function bor(...)
        local args = {...}
        local r = args[1] or 0
        for i = 2, #args do
            r = bor2(r, args[i])
        end
        return r
    end
    
    local function bxor2(a, b)
        if a < 0 then a = a + 4294967296 end
        if b < 0 then b = b + 4294967296 end
        local r = 0
        local p = 1
        while a > 0 or b > 0 do
            local ra = a % 2
            local rb = b % 2
            if ra ~= rb then
                r = r + p
            end
            a = (a - ra) / 2
            b = (b - rb) / 2
            p = p * 2
        end
        return r
    end
    
    local function bxor(...)
        local args = {...}
        local r = args[1] or 0
        for i = 2, #args do
            r = bxor2(r, args[i])
        end
        return r
    end
    
    bit.lshift = lshift
    bit.rshift = rshift
    bit.band = band
    bit.bor = bor
    bit.bxor = bxor
end

local band, bor, bxor, lshift, rshift = bit.band, bit.bor, bit.bxor, bit.lshift, bit.rshift

-- Configuration
local username = "YOUR_USERNAME"
local password = "YOUR_PASSWORD"

local init_url = "http://202.206.192.121"
local get_challenge_api = "http://202.206.192.121/cgi-bin/get_challenge"
local srun_portal_api = "http://202.206.192.121/cgi-bin/srun_portal"
local get_info_api = "http://202.206.192.121/cgi-bin/rad_user_info?callback=jQuery112406118340540763985_1556004912581&_=1556004912582"

local header = {
    ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/63.0.3239.26 Safari/537.36"
}
local n = "200"
local type_val = "1"
local ac_id = "1"
local enc = "srun_bx1"

-- Custom Base64 tables and functions
local _PADCHAR = "="
local _ALPHA = "LVoJPiCN2R8G90yg+hmFHuacZ1OWMnrsSTXkYpUq/3dlbfKwv6xztjI7DeBE45QA"

local function get_base64(s)
    if #s == 0 then
        return s
    end
    local x = {}
    local imax = #s - (#s % 3)
    for i = 1, imax, 3 do
        local b1 = string.byte(s, i)
        local b2 = string.byte(s, i + 1)
        local b3 = string.byte(s, i + 2)
        local b10 = bor(lshift(b1, 16), lshift(b2, 8), b3)
        
        table.insert(x, string.sub(_ALPHA, rshift(b10, 18) + 1, rshift(b10, 18) + 1))
        table.insert(x, string.sub(_ALPHA, band(rshift(b10, 12), 63) + 1, band(rshift(b10, 12), 63) + 1))
        table.insert(x, string.sub(_ALPHA, band(rshift(b10, 6), 63) + 1, band(rshift(b10, 6), 63) + 1))
        table.insert(x, string.sub(_ALPHA, band(b10, 63) + 1, band(b10, 63) + 1))
    end
    
    if #s - imax == 1 then
        local b1 = string.byte(s, imax + 1)
        local b10 = lshift(b1, 16)
        local c1 = string.sub(_ALPHA, rshift(b10, 18) + 1, rshift(b10, 18) + 1)
        local c2 = string.sub(_ALPHA, band(rshift(b10, 12), 63) + 1, band(rshift(b10, 12), 63) + 1)
        table.insert(x, c1 .. c2 .. _PADCHAR .. _PADCHAR)
    elseif #s - imax == 2 then
        local b1 = string.byte(s, imax + 1)
        local b2 = string.byte(s, imax + 2)
        local b10 = bor(lshift(b1, 16), lshift(b2, 8))
        local c1 = string.sub(_ALPHA, rshift(b10, 18) + 1, rshift(b10, 18) + 1)
        local c2 = string.sub(_ALPHA, band(rshift(b10, 12), 63) + 1, band(rshift(b10, 12), 63) + 1)
        local c3 = string.sub(_ALPHA, band(rshift(b10, 6), 63) + 1, band(rshift(b10, 6), 63) + 1)
        table.insert(x, c1 .. c2 .. c3 .. _PADCHAR)
    end
    return table.concat(x)
end

-- Shell utilities for MD5 and SHA1
local function md5(str)
    local tmp_file = "/tmp/md5_tmp"
    local f = io.open(tmp_file, "wb")
    f:write(str)
    f:close()
    local pf = io.popen("md5sum " .. tmp_file)
    local res = pf:read("*all")
    pf:close()
    os.remove(tmp_file)
    local hash = res:match("%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x")
    return hash and hash:lower()
end

local function sha1(msg)
    local h0 = 0x67452301
    local h1 = 0xEFCDAB89
    local h2 = 0x98BADCFE
    local h3 = 0x10325476
    local h4 = 0xC3D2E1F0

    local len = #msg
    local bits = len * 8
    
    msg = msg .. string.char(0x80)
    
    local mod = (#msg + 8) % 64
    if mod > 0 then
        msg = msg .. string.rep("\0", 64 - mod)
    end
    
    local len_bytes = {
        string.char(0),
        string.char(0),
        string.char(0),
        string.char(0),
        string.char(band(rshift(bits, 24), 0xff)),
        string.char(band(rshift(bits, 16), 0xff)),
        string.char(band(rshift(bits, 8), 0xff)),
        string.char(band(bits, 0xff))
    }
    msg = msg .. table.concat(len_bytes)
    
    for chunk_start = 1, #msg, 64 do
        local chunk = string.sub(msg, chunk_start, chunk_start + 63)
        local w = {}
        for i = 1, 16 do
            local idx = (i - 1) * 4 + 1
            w[i] = bor(
                lshift(string.byte(chunk, idx), 24),
                lshift(string.byte(chunk, idx + 1), 16),
                lshift(string.byte(chunk, idx + 2), 8),
                string.byte(chunk, idx + 3)
            )
        end
        for i = 17, 80 do
            local temp = bxor(w[i-3], w[i-8], w[i-14], w[i-16])
            w[i] = bor(lshift(temp, 1), rshift(temp, 31))
        end
        
        local a = h0
        local b = h1
        local c = h2
        local d = h3
        local e = h4
        
        for i = 1, 80 do
            local f, k
            if i >= 1 and i <= 20 then
                f = bor(band(b, c), band(bxor(b, 0xffffffff), d))
                k = 0x5A827999
            elseif i >= 21 and i <= 40 then
                f = bxor(b, c, d)
                k = 0x6ED9EBA1
            elseif i >= 41 and i <= 60 then
                f = bor(band(b, c), band(b, d), band(c, d))
                k = 0x8F1BBCDC
            else
                f = bxor(b, c, d)
                k = 0xCA62C1D6
            end
            
            local temp = band(bor(lshift(a, 5), rshift(a, 27)) + f + e + k + w[i], 0xffffffff)
            e = d
            d = c
            c = bor(lshift(b, 30), rshift(b, 2))
            b = a
            a = temp
        end
        
        h0 = band(h0 + a, 0xffffffff)
        h1 = band(h1 + b, 0xffffffff)
        h2 = band(h2 + c, 0xffffffff)
        h3 = band(h3 + d, 0xffffffff)
        h4 = band(h4 + e, 0xffffffff)
    end
    
    local function num_to_hex8(num)
        local hex = ""
        local chars = "0123456789abcdef"
        for idx = 1, 8 do
            local nibble = band(rshift(num, (8 - idx) * 4), 15)
            local c = string.sub(chars, nibble + 1, nibble + 1)
            hex = hex .. c
        end
        return hex
    end
    
    return num_to_hex8(h0) .. num_to_hex8(h1) .. num_to_hex8(h2) .. num_to_hex8(h3) .. num_to_hex8(h4)
end

local function hex_to_bin(hex)
    return (hex:gsub('..', function (cc)
        return string.char(tonumber(cc, 16))
    end))
end

local function hmac_md5(key, message)
    if #key > 64 then
        key = hex_to_bin(md5(key))
    end
    if #key < 64 then
        key = key .. string.rep("\0", 64 - #key)
    end
    
    local ipad = ""
    local opad = ""
    for i = 1, 64 do
        local k_byte = string.byte(key, i)
        ipad = ipad .. string.char(bxor(k_byte, 0x36))
        opad = opad .. string.char(bxor(k_byte, 0x5c))
    end
    
    local inner = md5(ipad .. message)
    local outer = md5(opad .. hex_to_bin(inner))
    return outer
end

-- XEncode Implementation
local function ordat(msg, idx)
    if idx <= #msg then
        return string.byte(msg, idx)
    end
    return 0
end

local function sencode(msg, key)
    local l = #msg
    local pwd = {}
    for i = 1, l, 4 do
        local val = bor(
            ordat(msg, i),
            lshift(ordat(msg, i + 1), 8),
            lshift(ordat(msg, i + 2), 16),
            lshift(ordat(msg, i + 3), 24)
        )
        table.insert(pwd, val)
    end
    if key then
        table.insert(pwd, l)
    end
    return pwd
end

local function lencode(msg, key)
    local l = #msg
    local ll = lshift(l - 1, 2)
    if key then
        local m = msg[l]
        if m < ll - 3 or m > ll then
            return nil
        end
        ll = m
    end
    local res = {}
    for i = 1, l do
        local val = msg[i]
        local c1 = string.char(band(val, 0xff))
        local c2 = string.char(band(rshift(val, 8), 0xff))
        local c3 = string.char(band(rshift(val, 16), 0xff))
        local c4 = string.char(band(rshift(val, 24), 0xff))
        table.insert(res, c1 .. c2 .. c3 .. c4)
    end
    local joined = table.concat(res)
    if key then
        return string.sub(joined, 1, ll)
    end
    return joined
end

local function get_xencode(msg, key)
    if msg == "" then
        return ""
    end
    local pwd = sencode(msg, true)
    local pwdk = sencode(key, false)
    while #pwdk < 4 do
        table.insert(pwdk, 0)
    end
    
    local n = #pwd - 1
    local z = pwd[n + 1]
    local y = pwd[1]
    local c = 0x9e3779b9
    local q = math.floor(6 + 52 / (n + 1))
    local d = 0
    
    while q > 0 do
        d = band(d + c, 0xffffffff)
        local e = band(rshift(d, 2), 3)
        local p = 0
        while p < n do
            y = pwd[p + 2]
            local m1 = bxor(rshift(z, 5), lshift(y, 2))
            local m2 = bxor(bxor(rshift(y, 3), lshift(z, 4)), bxor(d, y))
            local k_idx = bxor(band(p, 3), e)
            local m3 = bxor(pwdk[k_idx + 1], z)
            
            local m = band(m1 + m2, 0xffffffff)
            m = band(m + m3, 0xffffffff)
            
            pwd[p + 1] = band(pwd[p + 1] + m, 0xffffffff)
            z = pwd[p + 1]
            p = p + 1
        end
        y = pwd[1]
        local m1 = bxor(rshift(z, 5), lshift(y, 2))
        local m2 = bxor(bxor(rshift(y, 3), lshift(z, 4)), bxor(d, y))
        local k_idx = bxor(band(p, 3), e)
        local m3 = bxor(pwdk[k_idx + 1], z)
        
        local m = band(m1 + m2, 0xffffffff)
        m = band(m + m3, 0xffffffff)
        
        pwd[n + 1] = band(pwd[n + 1] + m, 0xffffffff)
        z = pwd[n + 1]
        q = q - 1
    end
    
    return lencode(pwd, false)
end

-- HTTP Client Auto-Selector (curl vs wget)
local has_curl = nil
local function get_http_client()
    if has_curl ~= nil then return has_curl end
    local f = io.popen("curl --version 2>/dev/null")
    if f then
        local res = f:read("*all")
        f:close()
        if res and res ~= "" then
            has_curl = true
            return true
        end
    end
    has_curl = false
    return false
end

local function http_get(url, headers)
    if get_http_client() then
        -- Use curl
        local header_args = ""
        if headers then
            for k, v in pairs(headers) do
                header_args = header_args .. string.format(" -H '%s: %s'", k, v)
            end
        end
        local cmd = string.format("curl -s -k --connect-timeout 10%s '%s' 2>/dev/null", header_args, url)
        local f = io.popen(cmd)
        if not f then return nil end
        local res = f:read("*all")
        f:close()
        return res
    else
        -- Fallback to wget (busybox or uclient-fetch)
        local ua_arg = ""
        if headers and headers["User-Agent"] then
            ua_arg = string.format(" -U '%s'", headers["User-Agent"])
        end
        local cmd = string.format("wget -4 -q -O - --no-check-certificate --timeout=10%s '%s' 2>&1", ua_arg, url)
        local f = io.popen(cmd)
        if not f then return nil end
        local res = f:read("*all")
        f:close()
        return res
    end
end

local function urlencode(str)
    if str then
        str = string.gsub(str, "\n", "\r\n")
        str = string.gsub(str, "([^%w %-%_%.%~])", function(c)
            return string.format("%%%02X", string.byte(c))
        end)
        str = string.gsub(str, " ", "+")
    end
    return str
end

local function make_url(base_url, params)
    if not params then return base_url end
    local parts = {}
    for k, v in pairs(params) do
        table.insert(parts, urlencode(tostring(k)) .. "=" .. urlencode(tostring(v)))
    end
    return base_url .. "?" .. table.concat(parts, "&")
end

-- Core Srun logic
local function get_chksum(token, u, hmd5, acid, ip, n_val, type_val, info)
    local chkstr = token .. u
    chkstr = chkstr .. token .. hmd5
    chkstr = chkstr .. token .. acid
    chkstr = chkstr .. token .. ip
    chkstr = chkstr .. token .. n_val
    chkstr = chkstr .. token .. type_val
    chkstr = chkstr .. token .. info
    return chkstr
end

local function get_info(u, p, ip, acid, enc_ver)
    return string.format(
        '{"username":"%s","password":"%s","ip":"%s","acid":"%s","enc_ver":"%s"}',
        u, p, ip, acid, enc_ver
    )
end

local function init_getip(init_url_val, headers)
    local res = http_get(init_url_val, headers)
    if not res then
        error("初始化获取IP失败，HTTP请求无响应")
    end
    local ip = res:match('ip%s*:%s*"([^"]+)"')
    if not ip then
        error("无法从Portal页面解析IP地址")
    end
    return ip
end

local function get_token(get_challenge_api_val, u, ip, headers)
    local now = math.floor(os.time() * 1000)
    local params = {
        callback = "jQuery112404953340710317169_" .. tostring(now),
        username = u,
        ip = ip,
        ["_"] = now
    }
    local url = make_url(get_challenge_api_val, params)
    local res = http_get(url, headers)
    if not res then
        error("获取Token失败，HTTP请求无响应")
    end
    local t = res:match('"challenge"%s*:%s*"([^"]+)"')
    if not t then
        error("从Challenge响应中解析Token失败: " .. res)
    end
    return t
end

local function login(srun_portal_api_val, u, hmd5, acid, ip, chksum, info_val, n_val, type_val, headers)
    local now = math.floor(os.time() * 1000)
    local params = {
        callback = "jQuery11240645308969735664_" .. tostring(now),
        action = "login",
        username = u,
        password = "{MD5}" .. hmd5,
        ac_id = acid,
        ip = ip,
        chksum = chksum,
        info = info_val,
        n = n_val,
        type = type_val,
        os = "windows+10",
        name = "windows",
        double_stack = "0",
        ["_"] = now
    }
    local url = make_url(srun_portal_api_val, params)
    return http_get(url, headers)
end

local function check_online()
    if get_http_client() then
        local cmd1 = 'HOME=/root PATH=/usr/sbin:/usr/bin:/sbin:/bin curl -s -k -o /dev/null -w "%{http_code}" --connect-timeout 5 "https://www.baidu.com" 2>/dev/null'
        local f1 = io.popen(cmd1)
        if f1 then
            local code = f1:read("*all")
            f1:close()
            if code:match("200") then return true end
        end
    else
        local cmd1 = 'HOME=/root PATH=/usr/sbin:/usr/bin:/sbin:/bin wget -4 -q -O /dev/null --no-check-certificate --timeout=5 -t 1 "https://www.baidu.com" 2>/dev/null && echo "ok"'
        local f1 = io.popen(cmd1)
        if f1 then
            local res = f1:read("*all")
            f1:close()
            if res:match("ok") then return true end
        end
    end
    return false
end

-- Main function
local function main()
    if check_online() then
        print("当前已处于在线状态，无需登录。")
        os.exit(0)
    end
    
    print("检测到外网未联通，开始执行登录流程...")
    
    print("初始化获取ip")
    local ip = init_getip(init_url, header)
    print("ip:" .. ip)
    os.execute("sleep 1")
    
    local token = get_token(get_challenge_api, username, ip, header)
    print("token为:" .. token)
    os.execute("sleep 1")
    
    local info_raw = get_info(username, password, ip, ac_id, enc)
    local xencoded = get_xencode(info_raw, token)
    local info_val = "{SRBX1}" .. get_base64(xencoded)
    local hmd5 = hmac_md5(token, password)
    
    local chkstr = get_chksum(token, username, hmd5, ac_id, ip, n, type_val, info_val)
    local chksum = sha1(chkstr)
    
    local login_res = login(srun_portal_api, username, hmd5, ac_id, ip, chksum, info_val, n, type_val, header)
    print("登录响应: " .. (login_res or "无"))
    os.execute("sleep 1")
    
    local info_res = http_get(get_info_api, header)
    print("计费状态: " .. (info_res or "无"))
end

local ok, err = pcall(main)
if not ok then
    print("连接异常或登录失败: " .. tostring(err))
    os.exit(1)
end
