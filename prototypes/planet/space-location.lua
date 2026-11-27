require "maraxsis-noise-expressions"
require "trench-noise-expressions"

local asteroid_util = require "__space-age__.prototypes.planet.asteroid-spawn-definitions"
local planet_map_gen = require "map-gen"

-- create custom asteroid_spawn_definitions for Maraxsis, based on Aquilo
-- vanilla Aquilo uses ``asteroid_util.fulgora_aquilo, 0.9``
-- re-using fulgora_aquilo preserves appropriate departure values for the Fulgora-Maraxsis connection 
local maraxsis_asteroids = table.deepcopy(asteroid_util.fulgora_aquilo)
-- replace Aquilo's ice-heavy ratios with metallic/carbonic-focused distribution
-- the 3,2,1,0 distribution is borrowed from vanilla Nauvis asteroid ratio
maraxsis_asteroids.type_ratios[2].ratios = {3, 2, 1, 0}
maraxsis_asteroids.type_ratios[3].ratios = {3, 2, 1, 0}
-- reduce spawn_probabilities to compensate for the ratio changes,
-- preserving the same total asteroid density as Aquilo
maraxsis_asteroids.probability_on_range_chunk[2].probability = asteroid_util.aquilo_chunks * 0.575
maraxsis_asteroids.probability_on_range_big[2].probability = asteroid_util.aquilo_big * 0.575
-- adapt the departure values for the Vulcanus-Maraxsis connection
-- preserving the custom Maraxsis destination values, which
-- prevents the connection from using the Aquilo ice-heavy ratio
local vulcanus_maraxsis_asteroids = table.deepcopy(maraxsis_asteroids)
vulcanus_maraxsis_asteroids.type_ratios[1].ratios = asteroid_util.vulcanus_ratio
vulcanus_maraxsis_asteroids.probability_on_range_chunk[1].probability = asteroid_util.vulcanus_chunks
vulcanus_maraxsis_asteroids.probability_on_range_medium[1].probability = asteroid_util.vulcanus_medium

local surface_properties = {
    ["day-night-cycle"] = 5 * minute,
    ["magnetic-field"] = 25,
    ["solar-power"] = 75,
    ["robot-energy-usage"] = 5,
    pressure = 200000,
    gravity = 20,
}

PlanetsLib:extend {
    type = "planet",
    name = "maraxsis",
    starting_area = 1,
    surface_properties = table.deepcopy(surface_properties),
    is_satellite = false,
    orbit = {
        distance = 17.5,
        orientation = 0.515,
        parent = { type = "space-location", name = "star" }
    },
    starmap_icon = "__maraxsis-classic__/graphics/planets/maraxsis-starmap-icon.png",
    starmap_icon_size = 512,
    icon = "__maraxsis-classic__/graphics/planets/maraxsis.png",
    icon_size = 256,
    solar_power_in_space = 150,
    asteroid_spawn_influence = 1,
    asteroid_spawn_definitions = asteroid_util.spawn_definitions(maraxsis_asteroids, 0.9),
    map_gen_settings = planet_map_gen.maraxsis(),
    draw_orbit = true,
    subgroup = "planets",
    order = "e-z[maraxsis]",
    persistent_ambient_sounds = {},
    flying_robot_energy_usage_multiplier = 1.5, -- todo: this doesnt work
    platform_surface_render_parameters = {
        platform_backdrop = {
            cloudiness = 1.0,
            surface_vertical_offset = 0.1,
            cloud_vertical_offset = 0.015,
            specular_intensity = 1,
            atmosphere_color = { 0.055, 0.09, 0.11, 0.1 },
            cloud_flow_intensity = 0.5,
            cloud_panning_rate = 0.5,
            rotation_seconds = -220,
            planet_axis = { -15.0, 212.0 },
            planet_axis_deviation_amplitude = { 10.0, 10.0 },
            planet_axis_deviation_seconds = { 390.5, 353.7 },
            position = { -680, 601 },
            parallax_strength = { 0.95, 0.95 },
            light_direction = { -0.42, 0.23, 0.67 },
            light_radius = 8.9,
            atmosphere_thickness = 0.02,
            light_intensity_contrast = 0.3,
            radius = 625,
            planet_surface = {
                filename = "__maraxsis-classic__/graphics/planets/maraxsis-surface.png",
                width = 2048,
                height = 1024,
                allow_forced_downscale = true

            },
            planet_normal = {
                filename = "__maraxsis-classic__/graphics/planets/maraxsis-reflectivity.png",
                width = 1,
                height = 1,
                x = 1,
                y = 0,
                allow_forced_downscale = true
            },
            planet_reflectivity = {
                filename = "__maraxsis-classic__/graphics/planets/maraxsis-reflectivity.png",
                width = 1,
                height = 1,
                x = 2,
                y = 0,
                allow_forced_downscale = true
            },
            global_cloud = {
                filename = "__maraxsis-classic__/graphics/planets/maraxsis-cloud.png",
                width = 2048,
                height = 1024,
                allow_forced_downscale = true
            },
            global_cloud_normal = {
                filename = "__maraxsis-classic__/graphics/planets/maraxsis-cloud-normal.png",
                width = 2048,
                height = 1024,
                allow_forced_downscale = true
            },
            global_cloud_flow = {
                filename = "__space-age__/graphics/space/aquilo-cloud-flow.png",
                width = 2048,
                height = 1024,
                allow_forced_downscale = true
            }
        }
    }
}

surface_properties["pressure"] = 800000
surface_properties["solar-power"] = 0

---@diagnostic disable-next-line: assign-type-mismatch
data:extend { maraxsis.merge(data.raw.planet.gleba, {
    name = "maraxsis-trench",
    starting_area = 1,
    surface_properties = table.deepcopy(surface_properties),
    hidden = true,
    hidden_in_factoriopedia = false,
    icon = "__maraxsis-classic__/graphics/technology/maraxsis-trench.png",
    icon_size = 256,
    order = "e-z[maraxsis]-[trench]",
    pollutant_type = "nil",
    draw_orbit = false,
    solar_power_in_space = 0,
    map_gen_settings = planet_map_gen["maraxsis-trench"](),
    distance = 0,
    label_orientation = 0,
    magnitude = 1,
    player_effects = "nil",
    orientation = 0,
    auto_save_on_first_trip = false,
    asteroid_spawn_definitions = "nil",
    flying_robot_energy_usage_multiplier = 1.5, -- todo: this doesnt work
}) }

data:extend { {
    type = "space-connection",
    name = "vulcanus-maraxsis",
    subgroup = "planet-connections",
    from = "vulcanus",
    to = "maraxsis",
    order = "f",
    length = 20000,
    asteroid_spawn_definitions = asteroid_util.spawn_definitions(vulcanus_maraxsis_asteroids)
} }

data:extend { {
    type = "space-connection",
    name = "fulgora-maraxsis",
    subgroup = "planet-connections",
    from = "fulgora",
    to = "maraxsis",
    order = "f",
    length = 20000,
    asteroid_spawn_definitions = asteroid_util.spawn_definitions(maraxsis_asteroids)
} }

if data.raw["planet"]["tenebris"] then
    data:extend { {
        type = "space-connection",
        name = "maraxsis-tenebris",
        subgroup = "planet-connections",
        from = "maraxsis",
        to = "tenebris",
        order = "g",
        length = 20000,
        asteroid_spawn_definitions = asteroid_util.spawn_definitions(asteroid_util.gleba_aquilo)
    } }
end
