-- Owns the Enchanted Meadow's shared day/night and weather presentation.
-- Uses Lighting/Atmosphere/Clouds only; gameplay and visibility remain readable.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local EnvironmentService = {}
local started = false
local weatherIndex = 1
local currentWeatherBrightness = 2.2

local DAY_LENGTH_SECONDS = 18 * 60
local WEATHER_INTERVAL_SECONDS = 180
local WEATHER_TRANSITION_SECONDS = 12
local WEATHER = {
    {
        Name = "Clear",
        CloudCover = 0.18,
        CloudDensity = 0.28,
        Brightness = 2.2,
        AtmosphereDensity = 0.22,
        Haze = 0.7,
        Ambient = Color3.fromRGB(130, 135, 150),
        OutdoorAmbient = Color3.fromRGB(145, 150, 160),
        Color = Color3.fromRGB(199, 220, 255),
    },
    {
        Name = "Cloudy",
        CloudCover = 0.62,
        CloudDensity = 0.58,
        Brightness = 1.85,
        AtmosphereDensity = 0.27,
        Haze = 1.1,
        Ambient = Color3.fromRGB(120, 126, 142),
        OutdoorAmbient = Color3.fromRGB(130, 137, 150),
        Color = Color3.fromRGB(190, 205, 225),
    },
    {
        Name = "Misty",
        CloudCover = 0.78,
        CloudDensity = 0.72,
        Brightness = 1.65,
        AtmosphereDensity = 0.34,
        Haze = 2.4,
        Ambient = Color3.fromRGB(126, 132, 145),
        OutdoorAmbient = Color3.fromRGB(132, 140, 154),
        Color = Color3.fromRGB(205, 218, 230),
    },
}

local atmosphere
local clouds
local colorCorrection

local function ensureEffects()
    atmosphere = Lighting:FindFirstChild("MeadowAtmosphere")
    if not atmosphere then
        atmosphere = Instance.new("Atmosphere")
        atmosphere.Name = "MeadowAtmosphere"
        atmosphere.Parent = Lighting
    end

    colorCorrection = Lighting:FindFirstChild("MeadowColorCorrection")
    if not colorCorrection then
        colorCorrection = Instance.new("ColorCorrectionEffect")
        colorCorrection.Name = "MeadowColorCorrection"
        colorCorrection.Parent = Lighting
    end

    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        clouds = terrain:FindFirstChildOfClass("Clouds")
        if not clouds then
            clouds = Instance.new("Clouds")
            clouds.Name = "MeadowClouds"
            clouds.Parent = terrain
        end
    end
end

local function tween(instance, duration, properties)
    if not instance then return end
    TweenService:Create(
        instance,
        TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        properties
    ):Play()
end

local function applyWeather(preset)
    currentWeatherBrightness = preset.Brightness
    tween(Lighting, WEATHER_TRANSITION_SECONDS, {
        Brightness = preset.Brightness,
        Ambient = preset.Ambient,
        OutdoorAmbient = preset.OutdoorAmbient,
    })
    tween(atmosphere, WEATHER_TRANSITION_SECONDS, {
        Density = preset.AtmosphereDensity,
        Haze = preset.Haze,
        Color = preset.Color,
    })
    tween(clouds, WEATHER_TRANSITION_SECONDS, {
        Cover = preset.CloudCover,
        Density = preset.CloudDensity,
    })
    tween(colorCorrection, WEATHER_TRANSITION_SECONDS, {
        Saturation = preset.Name == "Misty" and -0.08 or 0.04,
        Contrast = preset.Name == "Cloudy" and -0.03 or 0.02,
    })
    Lighting:SetAttribute("MeadowWeather", preset.Name)
    print("[Environment] Weather changed to " .. preset.Name)
end

function EnvironmentService:Start()
    if started then return end
    started = true
    ensureEffects()

    Lighting.Technology = Enum.Technology.Future
    Lighting.ClockTime = 8
    Lighting.GeographicLatitude = 25
    Lighting.EnvironmentDiffuseScale = 0.35
    Lighting.EnvironmentSpecularScale = 0.45
    Lighting.GlobalShadows = true
    Lighting.ShadowSoftness = 0.35

    atmosphere.Color = Color3.fromRGB(199, 220, 255)
    atmosphere.Decay = Color3.fromRGB(110, 145, 175)
    atmosphere.Glare = 0.12
    colorCorrection.TintColor = Color3.fromRGB(255, 248, 235)

    applyWeather(WEATHER[weatherIndex])

    task.spawn(function()
        local elapsed = 0
        local weatherElapsed = 0
        local step = 2
        while true do
            task.wait(step)
            elapsed += step
            weatherElapsed += step

            Lighting.ClockTime = (Lighting.ClockTime + (24 / DAY_LENGTH_SECONDS) * step) % 24
            local solarPhase = math.sin(((Lighting.ClockTime - 6) / 12) * math.pi)
            local daylight = math.clamp(0.32 + 0.68 * math.max(0, solarPhase), 0.32, 1)
            Lighting.Brightness = currentWeatherBrightness * daylight

            if weatherElapsed >= WEATHER_INTERVAL_SECONDS then
                weatherElapsed = 0
                weatherIndex = (weatherIndex % #WEATHER) + 1
                applyWeather(WEATHER[weatherIndex])
            end
        end
    end)

    print("[Environment] Dynamic day/night and weather started.")
end

return EnvironmentService
