/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KERNEL_H
#define KERNEL_H

/** Lanes on the screen. The last one is the ground. */
#define LANE_COUNT 8
/** Number of the ground. Nothing moves there. */
#define LANE_GROUND 7

/** Nothing is in the lane. */
#define KIND_EMPTY 0
/** A star is in the lane. */
#define KIND_STAR 1
/** Rocks are in the lane. */
#define KIND_ROCK 2

/** What is in each lane, such as KIND_STAR. */
extern unsigned char g_lane_kinds[];
/** Column of the star or the rock in each lane, 0 to 159. */
extern unsigned char g_lane_xs[];
/** Number of rocks in a lane, a value for NUSIZ1. */
extern unsigned char g_rock_size;
/** 0 or 8. It moves all pictures in the lanes. */
extern unsigned char g_twinkle;
/** Column of the catcher. */
extern unsigned char g_catcher_x;
/** Lane of the catcher. 0 is at the top. */
extern unsigned char g_catcher_lane;
/** First line of the picture of the catcher in g_art. */
extern unsigned char g_catcher_art;
/** Color of the sky. */
extern unsigned char g_sky_color;

/**
 * @brief Draws the text and all lanes. Must follow
 *        FrameWaitVisible.
 */
void KernelDraw(void);

#endif
