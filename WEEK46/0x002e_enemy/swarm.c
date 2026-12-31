/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "swarm.h"
#include "kernel.h"

/** Column at which the enemy begins again at the left. */
#define EDGE_RIGHT 148

void SwarmInit(void) {
    g_swarm_x = 0;
    g_sky_gap = 20;
}

void SwarmUpdate(void) {
    ++g_swarm_x;
    if (g_swarm_x == EDGE_RIGHT)
        g_swarm_x = 0;
}
