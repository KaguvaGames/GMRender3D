// Stand-in for Filament's private bluevk header: its public VulkanPlatform.h only needs the Vulkan types.
#pragma once
#define VK_NO_PROTOTYPES
#include "../vulkan/vulkan_core.h"
struct VkPhysicalDeviceVulkan11Features;
