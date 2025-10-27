(******************************************************************************)
(*                             libGPIOD2x_dynlite                             *)
(*                   free pascal wrapper around GPIOD library                 *)
(*                       https://github.com/brgl/libgpiod                     *)
(*                                                                            *)
(* Copyright (c) 2025 Ilya Medvedkov                                          *)
(******************************************************************************)
(*                                                                            *)
(* This source  is free software;  you can redistribute  it and/or modify  it *)
(* under the terms of the  GNU Lesser General Public License  as published by *)
(* the Free Software Foundation; either version 3 of the License (LGPL v3).   *)
(*                                                                            *)
(* This code is distributed in the  hope that it will  be useful, but WITHOUT *)
(* ANY  WARRANTY;  without even  the implied  warranty of MERCHANTABILITY  or *)
(* FITNESS FOR A PARTICULAR PURPOSE.                                          *)
(* See the GNU Lesser General Public License for more details.                *)
(*                                                                            *)
(* A copy of the GNU Lesser General Public License is available on the World  *)
(* Wide Web at <https://www.gnu.org/licenses/lgpl-3.0.html>.                  *)
(*                                                                            *)
(******************************************************************************)
{
  GPIOD library v.2.x.x
  SPDX-License-Identifier: LGPL-2.1-or-later
  SPDX-FileCopyrightText: 2017-2022 Bartosz Golaszewski <brgl@bgdev.pl>
}
unit libgpiod2x_dyn;

{$mode objfpc}{$H+}

{$packrecords c}

interface

uses dynlibs, ctypes, SysUtils;

const
{$if defined(UNIX) and not defined(darwin)}
  gpiod2xDLL: Array [0..0] of string = ('libgpiod2x.so');
{$ELSE}
{$ifdef WINDOWS}
  gpiod2xDLL: Array [0..0] of string = ('gpiod2x.dll');
{$endif}
{$endif}

const
  GPIOR_FAIL = -1;
  GPIOR_OK   = 0;

type
  {*
   * @struct gpiod_chip
   * @
   *
   * Refer to @ref chips for functions that operate on gpiod_chip.
   *
   * @
  }
 gpiod_chip = record
     {undefined structure}
   end;

  {*
   * @struct gpiod_chip_info
   * @
   *
   * Refer to @ref chip_info for functions that operate on gpiod_chip_info.
   *
   * @
   }
  gpiod_chip_info = record
      {undefined structure}
    end;

  {*
   * @struct gpiod_line_info
   * @
   *
   * Refer to @ref line_info for functions that operate on gpiod_line_info.
   *
   * @
   }
  gpiod_line_info = record
      {undefined structure}
    end;

  {*
   * @struct gpiod_line_settings
   * @
   *
   * Refer to @ref line_settings for functions that operate on
   * gpiod_line_settings.
   *
   * @
   }
  gpiod_line_settings = record
      {undefined structure}
    end;

  {*
   * @struct gpiod_line_config
   * @
   *
   * Refer to @ref line_config for functions that operate on gpiod_line_config.
   *
   * @
   }
  gpiod_line_config = record
      {undefined structure}
    end;

  {*
   * @struct gpiod_request_config
   * @
   *
   * Refer to @ref request_config for functions that operate on
   * gpiod_request_config.
   *
   * @
   }
  gpiod_request_config = record
      {undefined structure}
    end;

  {*
   * @struct gpiod_line_request
   * @
   *
   * Refer to @ref line_request for functions that operate on
   * gpiod_line_request.
   *
   * @
   }
  gpiod_line_request = record
      {undefined structure}
    end;

  {*
   * @struct gpiod_info_event
   * @
   *
   * Refer to @ref line_watch for functions that operate on gpiod_info_event.
   *
   * @
   }
  gpiod_info_event = record
      {undefined structure}
    end;

  {*
   * @struct gpiod_edge_event
   * @
   *
   * Refer to @ref edge_event for functions that operate on gpiod_edge_event.
   *
   * @
   }
  gpiod_edge_event = record
      {undefined structure}
    end;

  {*
   * @struct gpiod_edge_event_buffer
   * @
   *
   * Refer to @ref edge_event for functions that operate on
   * gpiod_edge_event_buffer.
   *
   * @
   }
  gpiod_edge_event_buffer = record
      {undefined structure}
    end;

  Pdword  = ^dword;
  Pgpiod_chip  = ^gpiod_chip;
  Pgpiod_chip_info  = ^gpiod_chip_info;
  Pgpiod_edge_event  = ^gpiod_edge_event;
  Pgpiod_edge_event_buffer  = ^gpiod_edge_event_buffer;
  Pgpiod_info_event  = ^gpiod_info_event;
  Pgpiod_line_config  = ^gpiod_line_config;
  Pgpiod_line_info  = ^gpiod_line_info;
  Pgpiod_line_request  = ^gpiod_line_request;
  Pgpiod_line_settings  = ^gpiod_line_settings;
  Pgpiod_line_value  = ^gpiod_line_value;
  Pgpiod_request_config  = ^gpiod_request_config;
  int64_t = cint64;
  uint64_t = cuint64;
  bool = cbool;


  gpiod_line_value = (
  GPIOD_LINE_VALUE_ERROR := -(1), {*< Returned to indicate an error when reading the value.  }
  GPIOD_LINE_VALUE_INACTIVE := 0, {*< Line is logically inactive.  }
  GPIOD_LINE_VALUE_ACTIVE := 1);  {*< Line is logically active.  }

  {*
   * @brief Direction settings.
    }
  {*< Request the line(s), but don't change direction.  }
  {*< Direction is input - for reading the value of an externally driven
  	 *   GPIO line.  }
  {*< Direction is output - for driving the GPIO line.  }
    gpiod_line_direction = (
      GPIOD_LINE_DIRECTION_ERROR := 0,
      GPIOD_LINE_DIRECTION_AS_IS := 1,
      GPIOD_LINE_DIRECTION_INPUT,
      GPIOD_LINE_DIRECTION_OUTPUT);

  {*
   * @brief Edge detection settings.
    }
  {*< Line edge detection is disabled.  }
  {*< Line detects rising edge events.  }
  {*< Line detects falling edge events.  }
  {*< Line detects both rising and falling edge events.  }
    gpiod_line_edge = (
      GPIOD_LINE_EDGE_NONE := 1,
      GPIOD_LINE_EDGE_RISING,
      GPIOD_LINE_EDGE_FALLING,
      GPIOD_LINE_EDGE_BOTH
      );

  {*
   * @brief Internal bias settings.
    }
  {*< Don't change the bias setting when applying line config.  }
  {*< The internal bias state is unknown.  }
  {*< The internal bias is disabled.  }
  {*< The internal pull-up bias is enabled.  }
  {*< The internal pull-down bias is enabled.  }
     gpiod_line_bias = (
        GPIOD_LINE_BIAS_AS_IS := 1,
        GPIOD_LINE_BIAS_UNKNOWN,
        GPIOD_LINE_BIAS_DISABLED,
        GPIOD_LINE_BIAS_PULL_UP,
        GPIOD_LINE_BIAS_PULL_DOWN);

  {*
   * @brief Drive settings.
    }
  {*< Drive setting is push-pull.  }
  {*< Line output is open-drain.  }
  {*< Line output is open-source.  }
      gpiod_line_drive = (
         GPIOD_LINE_DRIVE_PUSH_PULL := 1,
         GPIOD_LINE_DRIVE_OPEN_DRAIN,
         GPIOD_LINE_DRIVE_OPEN_SOURCE);

  {*
   * @brief Clock settings.
    }
  {*< Line uses the monotonic clock for edge event timestamps.  }
  {*< Line uses the realtime clock for edge event timestamps.  }
  {*< Line uses the hardware timestamp engine for event timestamps.  }
      gpiod_line_clock = (
         GPIOD_LINE_CLOCK_MONOTONIC := 1,
         GPIOD_LINE_CLOCK_REALTIME,
         GPIOD_LINE_CLOCK_HTE);

  gpiod_edge_event_type = (GPIOD_EDGE_EVENT_RISING_EDGE := 1,
    GPIOD_EDGE_EVENT_FALLING_EDGE);

  gpiod_info_event_type = (GPIOD_INFO_EVENT_LINE_REQUESTED := 1,
    GPIOD_INFO_EVENT_LINE_RELEASED,GPIOD_INFO_EVENT_LINE_CONFIG_CHANGED
    );

{
 *
 * @brief Open a chip by path.
 * @param path Path to the gpiochip device file.
 * @return GPIO chip object or NULL if an error occurred. The returned object
 *         must be closed by the caller using ::gpiod_chip_close.}
function gpiod_chip_open(const path: PAnsiChar) : Pgpiod_chip;
{*
 * @brief Close the chip and release all associated resources.
 * @param chip Chip to close.
}
procedure gpiod_chip_close(chip:Pgpiod_chip);
{
 *
 * @brief Get information about the chip.
 * @param chip GPIO chip object.
 * @return New GPIO chip info object or NULL if an error occurred. The returned
 *         object must be freed by the caller using ::gpiod_chip_info_free.}
function gpiod_chip_get_info(chip: Pgpiod_chip) : pgpiod_chip_info;
{*
 * @brief Get the path used to open the chip.
 * @param chip GPIO chip object.
 * @return Path to the file passed as argument to ::gpiod_chip_open. The
 *         returned pointer is valid for the lifetime of the chip object and
 *         must not be freed by the caller.
  }
function gpiod_chip_get_path(chip:Pgpiod_chip): Pansichar;
{
 *
 * @brief Get a snapshot of information about a line.
 * @param chip GPIO chip object.
 * @param offset The offset of the GPIO line.
 * @return New GPIO line info object or NULL if an error occurred. The returned
 *         object must be freed by the caller using ::gpiod_line_info_free.}
function gpiod_chip_get_line_info(chip: Pgpiod_chip;
                                  offset: Cardinal) : pgpiod_line_info;
{
 *
 * @brief Get a snapshot of the status of a line and start watching it for
 *        future changes.
 * @param chip GPIO chip object.
 * @param offset The offset of the GPIO line.
 * @return New GPIO line info object or NULL if an error occurred. The returned
 *         object must be freed by the caller using ::gpiod_line_info_free.
 * @note Line status does not include the line value. To monitor the line
 *       value the line must be requested as an input with edge detection set.}
function gpiod_chip_watch_line_info(chip: Pgpiod_chip;
                                    offset: Cardinal) : pgpiod_line_info;
{
 *
 * @brief Stop watching a line for status changes.
 * @param chip GPIO chip object.
 * @param offset The offset of the line to stop watching.
 * @return 0 on success, -1 on failure.}
function gpiod_chip_unwatch_line_info(chip: Pgpiod_chip;
                                      offset: dword) : longint;
{
 *
 * @brief Get the file descriptor associated with the chip.
 * @param chip GPIO chip object.
 * @return File descriptor number for the chip.
 *
 * This function never fails. The returned file descriptor must not be closed
 * by the caller. Call ::gpiod_chip_close to close the file descriptor by
 * closing the chip owning it.}
function gpiod_chip_get_fd(chip: Pgpiod_chip) : longint;
{
 *
 * @brief Wait for line status change events on any of the watched lines
 *        on the chip.
 * @param chip GPIO chip object.
 * @param timeout_ns Wait time limit in nanoseconds. If set to 0, the function
 *                   returns immediately. If set to a negative number, the
 *                   function blocks indefinitely until an event becomes
 *                   available.
 * @return 0 if wait timed out, -1 if an error occurred, 1 if an event is
 *         pending.}
function gpiod_chip_wait_info_event(chip: Pgpiod_chip;
                                    timeout_ns: int64_t) : longint;
{*
 * @brief Read a single line status change event from the chip.
 * @param chip GPIO chip object.
 * @return Newly read watch event object or NULL on error. The event must be
 *         freed by the caller using ::gpiod_info_event_free.
 * @note If no events are pending, this function will block.}
function gpiod_chip_read_info_event(chip : Pgpiod_chip) : Pgpiod_info_event;
{
 *
 * @brief Map a line's name to its offset within the chip.
 * @param chip GPIO chip object.
 * @param name Name of the GPIO line to map.
 * @return Offset of the line within the chip or -1 on error.
 * @note If a line with given name is not exposed by the chip, the function
 *       sets errno to ENOENT.}
function gpiod_chip_get_line_offset_from_name(chip: Pgpiod_chip;
                                              name: Pansichar) : longint;
{
 *
 * @brief Request a set of lines for exclusive usage.
 * @param chip GPIO chip object.
 * @param req_cfg Request config object. Can be NULL for default settings.
 * @param line_cfg Line config object.
 * @return New line request object or NULL if an error occurred. The request
 *         must be released by the caller using ::gpiod_line_request_release.}
function gpiod_chip_request_lines(chip: pgpiod_chip;
                                  req_cfg: pgpiod_request_config;
                                  line_cfg: pgpiod_line_config) : pgpiod_line_request;
{
 *
 * @
 *
 * @defgroup chip_info Chip info
 * @
 *
 * Functions for retrieving kernel information about chips.
 *
 * Line info object contains an immutable snapshot of a chip's status.
 *
 * The chip info contains all the publicly available information about a
 * chip.
 *
 * Some accessor methods return pointers. Those pointers refer to internal
 * fields. The lifetimes of those fields are tied to the lifetime of the
 * containing chip info object. Such pointers remain valid until
 * ::gpiod_chip_info_free is called on the containing chip info object. They
 * must not be freed by the caller.}{
 *
 * @brief Free a chip info object and release all associated resources.
 * @param info GPIO chip info object to free.}
procedure gpiod_chip_info_free(info: Pgpiod_chip_info);
{
 *
 * @brief Get the name of the chip as represented in the kernel.
 * @param info GPIO chip info object.
 * @return Valid pointer to a human-readable string containing the chip name.
 *         The string lifetime is tied to the chip info object so the pointer
 *         must not be freed by the caller.}
function gpiod_chip_info_get_name(info: Pgpiod_chip_info) : Pansichar;
{
 *
 * @brief Get the label of the chip as represented in the kernel.
 * @param info GPIO chip info object.
 * @return Valid pointer to a human-readable string containing the chip label.
 *         The string lifetime is tied to the chip info object so the pointer
 *         must not be freed by the caller.}
function gpiod_chip_info_get_label(info: Pgpiod_chip_info) : pansichar;
{
 *
 * @brief Get the number of lines exposed by the chip.
 * @param info GPIO chip info object.
 * @return Number of GPIO lines.}
function gpiod_chip_info_get_num_lines(info: Pgpiod_chip_info) : csize_t;
{*
 * @brief Free a line info object and release all associated resources.
 * @param info GPIO line info object to free.}
procedure gpiod_line_info_free(info:Pgpiod_line_info);
{
 *
 * @brief Copy a line info object.
 * @param info Line info to copy.
 * @return Copy of the line info or NULL on error. The returned object must
 *         be freed by the caller using :gpiod_line_info_free.}
function gpiod_line_info_copy(info: pgpiod_line_info) : pgpiod_line_info;
{
 *
 * @brief Get the offset of the line.
 * @param info GPIO line info object.
 * @return Offset of the line within the parent chip.
 *
 * The offset uniquely identifies the line on the chip. The combination of the
 * chip and offset uniquely identifies the line within the system.}
function gpiod_line_info_get_offset(info: Pgpiod_line_info) : dword;
{
 *
 * @brief Get the name of the line.
 * @param info GPIO line info object.
 * @return Name of the GPIO line as it is represented in the kernel.
 *         This function returns a valid pointer to a null-terminated string
 *         or NULL if the line is unnamed. The string lifetime is tied to the
 *         line info object so the pointer must not be freed.}
function gpiod_line_info_get_name(info: Pgpiod_line_info) : PAnsichar;
{
 *
 * @brief Check if the line is in use.
 * @param info GPIO line object.
 * @return True if the line is in use, false otherwise.
 *
 * The exact reason a line is busy cannot be determined from user space.
 * It may have been requested by another process or hogged by the kernel.
 * It only matters that the line is used and can't be requested until
 * released by the existing consumer.}
function gpiod_line_info_is_used(info: Pgpiod_line_info) : bool;
{
 *
 * @brief Get the name of the consumer of the line.
 * @param info GPIO line info object.
 * @return Name of the GPIO consumer as it is represented in the kernel.
 *         This function returns a valid pointer to a null-terminated string
 *         or NULL if the consumer name is not set.
 *         The string lifetime is tied to the line info object so the pointer
 *         must not be freed.}
function gpiod_line_info_get_consumer(info: Pgpiod_line_info) : pansichar;
{
 *
 * @brief Get the direction setting of the line.
 * @param info GPIO line info object.
 * @return Returns ::GPIOD_LINE_DIRECTION_INPUT or
 *         ::GPIOD_LINE_DIRECTION_OUTPUT.}
function gpiod_line_info_get_direction(info: pgpiod_line_info) : gpiod_line_direction;
{
 *
 * @brief Get the edge detection setting of the line.
 * @param info GPIO line info object.
 * @return Returns ::GPIOD_LINE_EDGE_NONE, ::GPIOD_LINE_EDGE_RISING,
 *         ::GPIOD_LINE_EDGE_FALLING or ::GPIOD_LINE_EDGE_BOTH.}
function gpiod_line_info_get_edge_detection(info: pgpiod_line_info) : gpiod_line_edge;
{
 *
 * @brief Get the bias setting of the line.
 * @param info GPIO line object.
 * @return Returns ::GPIOD_LINE_BIAS_PULL_UP, ::GPIOD_LINE_BIAS_PULL_DOWN,
 *         ::GPIOD_LINE_BIAS_DISABLED or ::GPIOD_LINE_BIAS_UNKNOWN.}
function gpiod_line_info_get_bias(info: pgpiod_line_info) : gpiod_line_bias;
{
 *
 * @brief Get the drive setting of the line.
 * @param info GPIO line info object.
 * @return Returns ::GPIOD_LINE_DRIVE_PUSH_PULL, ::GPIOD_LINE_DRIVE_OPEN_DRAIN
 *         or ::GPIOD_LINE_DRIVE_OPEN_SOURCE.}
function gpiod_line_info_get_drive(info: pgpiod_line_info) : gpiod_line_drive;
{
 *
 * @brief Check if the logical value of the line is inverted compared to the
 *        physical.
 * @param info GPIO line object.
 * @return True if the line is "active-low", false otherwise.}
function gpiod_line_info_is_active_low(info: Pgpiod_line_info) : bool;
{
 *
 * @brief Check if the line is debounced (either by hardware or by the kernel
 *        software debouncer).
 * @param info GPIO line info object.
 * @return True if the line is debounced, false otherwise.}
function gpiod_line_info_is_debounced(info: Pgpiod_line_info) : bool;
{
 *
 * @brief Get the debounce period of the line, in microseconds.
 * @param info GPIO line info object.
 * @return Debounce period in microseconds.
 *         0 if the line is not debounced.}
function gpiod_line_info_get_debounce_period_us(info: Pgpiod_line_info) : dword;
{
 *
 * @brief Get the event clock setting used for edge event timestamps for the
 *        line.
 * @param info GPIO line info object.
 * @return Returns ::GPIOD_LINE_CLOCK_MONOTONIC, ::GPIOD_LINE_CLOCK_HTE or
 *         ::GPIOD_LINE_CLOCK_REALTIME.}
function gpiod_line_info_get_event_clock(info: pgpiod_line_info) : gpiod_line_clock;
{*
 * @brief Free the info event object and release all associated resources.
 * @param event Info event to free. }
procedure gpiod_info_event_free(event:Pgpiod_info_event);
{
 *
 * @brief Get the event type of the status change event.
 * @param event Line status watch event.
 * @return One of ::GPIOD_INFO_EVENT_LINE_REQUESTED,
 *         ::GPIOD_INFO_EVENT_LINE_RELEASED or
 *         ::GPIOD_INFO_EVENT_LINE_CONFIG_CHANGED.}
function gpiod_info_event_get_event_type(event: pgpiod_info_event) : gpiod_info_event_type;
{
 *
 * @brief Get the timestamp of the event.
 * @param event Line status watch event.
 * @return Timestamp in nanoseconds, read from the monotonic clock.}
function gpiod_info_event_get_timestamp_ns(event: Pgpiod_info_event) : uint64_t;
{
 *
 * @brief Get the snapshot of line-info associated with the event.
 * @param event Line info event object.
 * @return Returns a pointer to the line-info object associated with the event.
 *         The object lifetime is tied to the event object, so the pointer must
 *         be not be freed by the caller.
 * @warning Thread-safety:
 *          Since the line-info object is tied to the event, different threads
 *          may not operate on the event and line-info at the same time. The
 *          line-info can be copied using ::gpiod_line_info_copy in order to
 *          create a standalone object - which then may safely be used from a
 *          different thread concurrently.}
function gpiod_info_event_get_line_info(event: pgpiod_info_event) : pgpiod_line_info;
{
 *
 * @
 *
 * @defgroup line_settings Line settings objects
 * @
 *
 * Functions for manipulating line settings objects.
 *
 * Line settings object contains a set of line properties that can be used
 * when requesting lines or reconfiguring an existing request.
 *
 * Mutators in general can only fail if the new property value is invalid. The
 * return values can be safely ignored - the object remains valid even after
 * a mutator fails and simply uses the sane default appropriate for given
 * property.}{
 *
 * @brief Create a new line settings object.
 * @return New line settings object or NULL on error. The returned object must
 *         be freed by the caller using ::gpiod_line_settings_free.}
function gpiod_line_settings_new() : pgpiod_line_settings;
{
 *
 * @brief Free the line settings object and release all associated resources.
 * @param settings Line settings object.}
procedure gpiod_line_settings_free(settings: Pgpiod_line_settings);
{
 *
 * @brief Reset the line settings object to its default values.
 * @param settings Line settings object.}
procedure gpiod_line_settings_reset(settings: Pgpiod_line_settings);
{
 *
 * @brief Copy the line settings object.
 * @param settings Line settings object to copy.
 * @return New line settings object that must be freed using
 *         ::gpiod_line_settings_free or NULL on failure.}
function gpiod_line_settings_copy(settings: pgpiod_line_settings) : pgpiod_line_settings;
{
 *
 * @brief Set direction.
 * @param settings Line settings object.
 * @param direction New direction.
 * @return 0 on success, -1 on error.}
function gpiod_line_settings_set_direction(settings: Pgpiod_line_settings;
                                           direction: gpiod_line_direction) : longint;
{
 *
 * @brief Get direction.
 * @param settings Line settings object.
 * @return Current direction.}
function gpiod_line_settings_get_direction(settings: pgpiod_line_settings) : gpiod_line_direction;
{
 *
 * @brief Set edge detection.
 * @param settings Line settings object.
 * @param edge New edge detection setting.
 * @return 0 on success, -1 on failure.}
function gpiod_line_settings_set_edge_detection(settings: Pgpiod_line_settings;
                                                edge: gpiod_line_edge) : longint;
{
 *
 * @brief Get edge detection.
 * @param settings Line settings object.
 * @return Current edge detection setting.}
function gpiod_line_settings_get_edge_detection(settings: pgpiod_line_settings) : gpiod_line_edge;
{
 *
 * @brief Set bias.
 * @param settings Line settings object.
 * @param bias New bias.
 * @return 0 on success, -1 on failure.}
function gpiod_line_settings_set_bias(settings: Pgpiod_line_settings;
                                      bias: gpiod_line_bias) : longint;
{
 *
 * @brief Get bias.
 * @param settings Line settings object.
 * @return Current bias setting.}
function gpiod_line_settings_get_bias(settings: pgpiod_line_settings) : gpiod_line_bias;
{
 *
 * @brief Set drive.
 * @param settings Line settings object.
 * @param drive New drive setting.
 * @return 0 on success, -1 on failure.}
function gpiod_line_settings_set_drive(settings: Pgpiod_line_settings;
                                       drive: gpiod_line_drive) : longint;
{
 *
 * @brief Get drive.
 * @param settings Line settings object.
 * @return Current drive setting.}
function gpiod_line_settings_get_drive(settings: Pgpiod_line_settings) : gpiod_line_drive;
{
 *
 * @brief Set active-low setting.
 * @param settings Line settings object.
 * @param active_low New active-low setting.}
procedure gpiod_line_settings_set_active_low(settings: Pgpiod_line_settings;
                                             active_low: bool);
{
 *
 * @brief Get active-low setting.
 * @param settings Line settings object.
 * @return True if active-low is enabled, false otherwise.}
function gpiod_line_settings_get_active_low(settings: Pgpiod_line_settings) : bool;
{
 *
 * @brief Set debounce period.
 * @param settings Line settings object.
 * @param period New debounce period in microseconds.}
procedure gpiod_line_settings_set_debounce_period_us(settings: Pgpiod_line_settings;
                                                     period: dword);
{
 *
 * @brief Get debounce period.
 * @param settings Line settings object.
 * @return Current debounce period in microseconds.}
function gpiod_line_settings_get_debounce_period_us(settings: Pgpiod_line_settings) : dword;
{
 *
 * @brief Set event clock.
 * @param settings Line settings object.
 * @param event_clock New event clock.
 * @return 0 on success, -1 on failure.}
function gpiod_line_settings_set_event_clock(settings: Pgpiod_line_settings;
                                             event_clock: gpiod_line_clock) : longint;
{
 *
 * @brief Get event clock setting.
 * @param settings Line settings object.
 * @return Current event clock setting.}
function gpiod_line_settings_get_event_clock(settings: Pgpiod_line_settings) : gpiod_line_clock;
{
 *
 * @brief Set the output value.
 * @param settings Line settings object.
 * @param value New output value.
 * @return 0 on success, -1 on failure.}
function gpiod_line_settings_set_output_value(settings: Pgpiod_line_settings;
                                              value: gpiod_line_value) : longint;
{
 *
 * @brief Get the output value.
 * @param settings Line settings object.
 * @return Current output value.}
function gpiod_line_settings_get_output_value(settings: Pgpiod_line_settings) : gpiod_line_value;
{
 *
 * @
 *
 * @defgroup line_config Line configuration objects
 * @
 *
 * Functions for manipulating line configuration objects.
 *
 * The line-config object contains the configuration for lines that can be
 * used in two cases:
 *  - when making a line request
 *  - when reconfiguring a set of already requested lines.
 *
 * A new line-config object is empty. Using it in a request will lead to an
 * error. In order to a line-config to become useful, it needs to be assigned
 * at least one offset-to-settings mapping by calling
 * ::gpiod_line_config_add_line_settings.
 *
 * When calling ::gpiod_chip_request_lines, the library will request all
 * offsets that were assigned settings in the order that they were assigned.
 * If any of the offsets was duplicated, the last one will take precedence.}{
 *
 * @brief Create a new line config object.
 * @return New line config object or NULL on error. The returned object must
 *         be freed by the caller using ::gpiod_line_config_free.}
function gpiod_line_config_new() : pgpiod_line_config;
{
 *
 * @brief Free the line config object and release all associated resources.
 * @param config Line config object to free.}
procedure gpiod_line_config_free(config: Pgpiod_line_config);
{
 *
 * @brief Reset the line config object.
 * @param config Line config object to free.
 *
 * Resets the entire configuration stored in the object. This is useful if
 * the user wants to reuse the object without reallocating it.}
procedure gpiod_line_config_reset(config: Pgpiod_line_config);
{
 *
 * @brief Add line settings for a set of offsets.
 * @param config Line config object.
 * @param offsets Array of offsets for which to apply the settings.
 * @param num_offsets Number of offsets stored in the offsets array.
 * @param settings Line settings to apply.
 * @return 0 on success, -1 on failure.}
function gpiod_line_config_add_line_settings(config: Pgpiod_line_config;
                                             offsets: Pdword;
                                             num_offsets: csize_t;
                                             settings: Pgpiod_line_settings) : longint;
{
 *
 * @brief Get line settings for offset.
 * @param config Line config object.
 * @param offset Offset for which to get line settings.
 * @return New line settings object (must be freed by the caller) or NULL on
 *         error.}
function gpiod_line_config_get_line_settings(config: pgpiod_line_config;
                                             offset: cardinal) : pgpiod_line_settings;
{
 *
 * @brief Set output values for a number of lines.
 * @param config Line config object.
 * @param values Buffer containing the output values.
 * @param num_values Number of values in the buffer.
 * @return 0 on success, -1 on error.
 *
 * This is a helper that allows users to set multiple (potentially different)
 * output values at once while using the same line settings object. Instead of
 * modifying the output value in the settings object and calling
 * ::gpiod_line_config_add_line_settings multiple times, we can specify the
 * settings, add them for a set of offsets and then call this function to
 * set the output values.
 *
 * Values set by this function override whatever values were specified in the
 * regular line settings.
 *
 * Each value must be associated with the line identified by the corresponding
 * entry in the offset array filled by
 * ::gpiod_line_request_get_requested_offsets.}
function gpiod_line_config_set_output_values(config: Pgpiod_line_config;
                                             values: Pgpiod_line_value;
                                             num_values: csize_t) : longint;
{
 *
 * @brief Get the number of configured line offsets.
 * @param config Line config object.
 * @return Number of offsets for which line settings have been added.}
function gpiod_line_config_get_num_configured_offsets(config: Pgpiod_line_config) : csize_t;
{
 *
 * @brief Get configured offsets.
 * @param config Line config object.
 * @param offsets Array to store offsets.
 * @param max_offsets Number of offsets that can be stored in the offsets array.
 * @return Number of offsets stored in the offsets array.
 *
 * If max_offsets is lower than the number of lines actually requested (this
 * value can be retrieved using ::gpiod_line_config_get_num_configured_offsets),
 * then only up to max_lines offsets will be stored in offsets.}
function gpiod_line_config_get_configured_offsets(config: Pgpiod_line_config;
                                                  offsets: Pdword;
                                                  max_offsets: csize_t) : csize_t;
{
 *
 * @
 *
 * @defgroup request_config Request configuration objects
 * @
 *
 * Functions for manipulating request configuration objects.
 *
 * Request config objects are used to pass a set of options to the kernel at
 * the time of the line request. The mutators don't return error values. If the
 * values are invalid, in general they are silently adjusted to acceptable
 * ranges.}{
 *
 * @brief Create a new request config object.
 * @return New request config object or NULL on error. The returned object must
 *         be freed by the caller using ::gpiod_request_config_free.}
function gpiod_request_config_new() : pgpiod_request_config;
{
 *
 * @brief Free the request config object and release all associated resources.
 * @param config Line config object.}
procedure gpiod_request_config_free(config: Pgpiod_request_config);
{
 *
 * @brief Set the consumer name for the request.
 * @param config Request config object.
 * @param consumer Consumer name.
 * @note If the consumer string is too long, it will be truncated to the max
 *       accepted length.}
procedure gpiod_request_config_set_consumer(config: Pgpiod_request_config;
                                            consumer: Pansichar);
{
 *
 * @brief Get the consumer name configured in the request config.
 * @param config Request config object.
 * @return Consumer name stored in the request config.}
function gpiod_request_config_get_consumer(config: Pgpiod_request_config) : pansichar;
{
 *
 * @brief Set the size of the kernel event buffer for the request.
 * @param config Request config object.
 * @param event_buffer_size New event buffer size.
 * @note The kernel may adjust the value if it's too high. If set to 0, the
 *       default value will be used.
 * @note The kernel buffer is distinct from and independent of the user space
 *       buffer (::gpiod_edge_event_buffer_new).}
procedure gpiod_request_config_set_event_buffer_size(config: Pgpiod_request_config;
                                                     event_buffer_size: csize_t);
{
 *
 * @brief Get the edge event buffer size for the request config.
 * @param config Request config object.
 * @return Edge event buffer size setting from the request config.}
function gpiod_request_config_get_event_buffer_size(config: Pgpiod_request_config) : csize_t;
{
 *
 * @
 *
 * @defgroup line_request Line request operations
 * @
 *
 * Functions allowing interactions with requested lines.}{
 *
 * @brief Release the requested lines and free all associated resources.
 * @param request Line request object to release.}
procedure gpiod_line_request_release(request: Pgpiod_line_request);
{
 *
 * @brief Get the name of the chip this request was made on.
 * @param request Line request object.
 * @return Name the GPIO chip device. The returned pointer is valid for the
 * lifetime of the request object and must not be freed by the caller.}
function gpiod_line_request_get_chip_name(request: Pgpiod_line_request) : pansichar;
{
 *
 * @brief Get the number of lines in the request.
 * @param request Line request object.
 * @return Number of requested lines.}
function gpiod_line_request_get_num_requested_lines(request: Pgpiod_line_request) : csize_t;
{
 *
 * @brief Get the offsets of the lines in the request.
 * @param request Line request object.
 * @param offsets Array to store offsets.
 * @param max_offsets Number of offsets that can be stored in the offsets array.
 * @return Number of offsets stored in the offsets array.
 *
 * If max_offsets is lower than the number of lines actually requested (this
 * value can be retrieved using ::gpiod_line_request_get_num_requested_lines),
 * then only up to max_lines offsets will be stored in offsets.}
function gpiod_line_request_get_requested_offsets(request: Pgpiod_line_request;
                                                  offsets: Pdword;
                                                  max_offsets: csize_t) : csize_t;
{
 *
 * @brief Get the value of a single requested line.
 * @param request Line request object.
 * @param offset The offset of the line of which the value should be read.
 * @return Returns 1 or 0 on success and -1 on error.}
function gpiod_line_request_get_value(request: pgpiod_line_request;
                                      offset: Cardinal) : gpiod_line_value;
{
 *
 * @brief Get the values of a subset of requested lines.
 * @param request GPIO line request.
 * @param num_values Number of lines for which to read values.
 * @param offsets Array of offsets identifying the subset of requested lines
 *                from which to read values.
 * @param values Array in which the values will be stored. Must be sized
 *               to hold \p num_values entries. Each value is associated with
 *               the line identified by the corresponding entry in \p offsets.
 * @return 0 on success, -1 on failure.}
function gpiod_line_request_get_values_subset(request: Pgpiod_line_request;
                                              num_values: csize_t;
                                              offsets: Pdword;
                                              values: Pgpiod_line_value) : longint;
{
 *
 * @brief Get the values of all requested lines.
 * @param request GPIO line request.
 * @param values Array in which the values will be stored. Must be sized to
 *               hold the number of lines filled by
 *               ::gpiod_line_request_get_num_requested_lines.
 *               Each value is associated with the line identified by the
 *               corresponding entry in the offset array filled by
 *               ::gpiod_line_request_get_requested_offsets.
 * @return 0 on success, -1 on failure.}
function gpiod_line_request_get_values(request: Pgpiod_line_request;
                                       values: Pgpiod_line_value) : longint;
{
 *
 * @brief Set the value of a single requested line.
 * @param request Line request object.
 * @param offset The offset of the line for which the value should be set.
 * @param value Value to set.
 * @return 0 on success, -1 on failure.}
function gpiod_line_request_set_value(request: Pgpiod_line_request;
                                      offset: dword;
                                      value: gpiod_line_value) : longint;
{
 *
 * @brief Set the values of a subset of requested lines.
 * @param request GPIO line request.
 * @param num_values Number of lines for which to set values.
 * @param offsets Array of offsets, containing the number of entries specified
 *                by \p num_values, identifying the requested lines for
 *                which to set values.
 * @param values Array of values to set, containing the number of entries
 *               specified by \p num_values. Each value is associated with the
 *               line identified by the corresponding entry in \p offsets.
 * @return 0 on success, -1 on failure.}
function gpiod_line_request_set_values_subset(request: Pgpiod_line_request;
                                              num_values: csize_t;
                                              offsets: Pdword;
                                              values: Pgpiod_line_value) : longint;
{
 *
 * @brief Set the values of all lines associated with a request.
 * @param request GPIO line request.
 * @param values Array containing the values to set. Must be sized to
 *               contain the number of lines filled by
 *               ::gpiod_line_request_get_num_requested_lines.
 *               Each value is associated with the line identified by the
 *               corresponding entry in the offset array filled by
 *               ::gpiod_line_request_get_requested_offsets.
 * @return 0 on success, -1 on failure.}
function gpiod_line_request_set_values(request: Pgpiod_line_request;
                                       values: Pgpiod_line_value) : longint;
{
 *
 * @brief Update the configuration of lines associated with a line request.
 * @param request GPIO line request.
 * @param config New line config to apply.
 * @return 0 on success, -1 on failure.
 * @note The new line configuration completely replaces the old.
 * @note Any requested lines without overrides are configured to the requested
 *       defaults.
 * @note Any configured overrides for lines that have not been requested
 *       are silently ignored.}
function gpiod_line_request_reconfigure_lines(request: Pgpiod_line_request;
                                              config: Pgpiod_line_config) : longint;
{
 *
 * @brief Get the file descriptor associated with a line request.
 * @param request GPIO line request.
 * @return The file descriptor associated with the request.
 *         This function never fails.
 *         The returned file descriptor must not be closed by the caller.
 *         Call ::gpiod_line_request_release to close the file.}
function gpiod_line_request_get_fd(request: Pgpiod_line_request) : longint;
{
 *
 * @brief Wait for edge events on any of the requested lines.
 * @param request GPIO line request.
 * @param timeout_ns Wait time limit in nanoseconds. If set to 0, the function
 *                   returns immediately. If set to a negative number, the
 *                   function blocks indefinitely until an event becomes
 *                   available.
 * @return 0 if wait timed out, -1 if an error occurred, 1 if an event is
 *         pending.
 *
 * Lines must have edge detection set for edge events to be emitted.
 * By default edge detection is disabled.}
function gpiod_line_request_wait_edge_events(request: Pgpiod_line_request;
                                             timeout_ns: int64_t) : longint;
{
 *
 * @brief Read a number of edge events from a line request.
 * @param request GPIO line request.
 * @param buffer Edge event buffer, sized to hold at least \p max_events.
 * @param max_events Maximum number of events to read.
 * @return On success returns the number of events read from the file
 *         descriptor, on failure return -1.
 * @note This function will block if no event was queued for the line request.
 * @note Any exising events in the buffer are overwritten. This is not an
 *       append operation.}
function gpiod_line_request_read_edge_events(request: Pgpiod_line_request;
                                             buffer: Pgpiod_edge_event_buffer;
                                             max_events: csize_t) : longint;
{*
 * @brief Free the edge event object.
 * @param event Edge event object to free. }
procedure gpiod_edge_event_free(event:Pgpiod_edge_event);
{
 *
 * @brief Copy the edge event object.
 * @param event Edge event to copy.
 * @return Copy of the edge event or NULL on error. The returned object must
 *         be freed by the caller using ::gpiod_edge_event_free.}
function gpiod_edge_event_copy(event: pgpiod_edge_event) : pgpiod_edge_event;
{
 *
 * @brief Get the event type.
 * @param event GPIO edge event.
 * @return The event type (::GPIOD_EDGE_EVENT_RISING_EDGE or
 *         ::GPIOD_EDGE_EVENT_FALLING_EDGE).}
function gpiod_edge_event_get_event_type(event: pgpiod_edge_event) : gpiod_edge_event_type;
{
 *
 * @brief Get the timestamp of the event.
 * @param event GPIO edge event.
 * @return Timestamp in nanoseconds.
 * @note The source clock for the timestamp depends on the event_clock
 *       setting for the line.}
function gpiod_edge_event_get_timestamp_ns(event: Pgpiod_edge_event) : uint64_t;
{
 *
 * @brief Get the offset of the line which triggered the event.
 * @param event GPIO edge event.
 * @return Line offset.}
function gpiod_edge_event_get_line_offset(event: Pgpiod_edge_event) : dword;
{
 *
 * @brief Get the global sequence number of the event.
 * @param event GPIO edge event.
 * @return Sequence number of the event in the series of events for all lines
 *         in the associated line request.}
function gpiod_edge_event_get_global_seqno(event: Pgpiod_edge_event) : dword;
{
 *
 * @brief Get the event sequence number specific to the line.
 * @param event GPIO edge event.
 * @return Sequence number of the event in the series of events only for this
 *         line within the lifetime of the associated line request.}
function gpiod_edge_event_get_line_seqno(event: Pgpiod_edge_event) : dword;
{
 *
 * @brief Create a new edge event buffer.
 * @param capacity Number of events the buffer can store (min = 1, max = 1024).
 * @return New edge event buffer or NULL on error.
 * @note If capacity equals 0, it will be set to a default value of 64. If
 *       capacity is larger than 1024, it will be limited to 1024.
 * @note The user space buffer is independent of the kernel buffer
 *       (::gpiod_request_config_set_event_buffer_size). As the user space
 *       buffer is filled from the kernel buffer, there is no benefit making
 *       the user space buffer larger than the kernel buffer.
 *       The default kernel buffer size for each request is (16 
 * num_lines).}
function gpiod_edge_event_buffer_new(capacity: csize_t) : pgpiod_edge_event_buffer;
{
 *
 * @brief Get the capacity (the max number of events that can be stored) of
 *        the event buffer.
 * @param buffer Edge event buffer.
 * @return The capacity of the buffer.}
function gpiod_edge_event_buffer_get_capacity(buffer: Pgpiod_edge_event_buffer) : csize_t;
{
 *
 * @brief Free the edge event buffer and release all associated resources.
 * @param buffer Edge event buffer to free.}
procedure gpiod_edge_event_buffer_free(buffer: Pgpiod_edge_event_buffer);
{
 *
 * @brief Get an event stored in the buffer.
 * @param buffer Edge event buffer.
 * @param index Index of the event in the buffer.
 * @return Pointer to an event stored in the buffer. The lifetime of the
 *         event is tied to the buffer object. Users must not free the event
 *         returned by this function.
 * @warning Thread-safety:
 *          Since events are tied to the buffer instance, different threads
 *          may not operate on the buffer and any associated events at the same
 *          time. Events can be copied using ::gpiod_edge_event_copy in order
 *          to create a standalone objects - which each may safely be used from
 *          a different thread concurrently.}
function gpiod_edge_event_buffer_get_event(buffer: pgpiod_edge_event_buffer;
                                           index: Cardinal) : pgpiod_edge_event;
{
 *
 * @brief Get the number of events a buffer has stored.
 * @param buffer Edge event buffer.
 * @return Number of events stored in the buffer.}
function gpiod_edge_event_buffer_get_num_events(buffer: Pgpiod_edge_event_buffer) : csize_t;
{
 *
 * @
 *
 * @defgroup misc Stuff that didn't fit anywhere else
 * @
 *
 * Various libgpiod-related functions.}{
 *
 * @brief Check if the file pointed to by path is a GPIO chip character device.
 * @param path Path to check.
 * @return True if the file exists and is either a GPIO chip character device
 *         or a symbolic link to one.}
function gpiod_is_gpiochip_device(path: Pansichar) : bool;
{*
 * @brief Get the API version of the library as a human-readable string.
 * @return A valid pointer to a human-readable string containing the library
 *         version. The pointer is valid for the lifetime of the program and
 *         must not be freed by the caller. }
function gpiod_api_version() : Pansichar;

function Isgpiod2xloaded: boolean; 
function Initgpiod2xInterface(const aLibs : Array of String): boolean; overload; 
function Destroygpiod2xInterface: boolean; 

implementation

var
  gpiod2xloaded: boolean = False;
  gpiod2xLib: Array of HModule;
resourcestring
  SFailedToLoadgpiod2x = 'Failed to load gpiod2x library';

type

  p_gpiod_chip_open = function(const path: PAnsiChar) : Pgpiod_chip; cdecl;
  p_gpiod_chip_close = procedure(chip:Pgpiod_chip); cdecl;
  p_gpiod_chip_get_info = function(chip: Pgpiod_chip) : pgpiod_chip_info; cdecl;
  p_gpiod_chip_get_path = function(chip: Pgpiod_chip) : pansichar; cdecl;
  p_gpiod_chip_get_line_info = function(chip: Pgpiod_chip;
                                        offset: Cardinal) : pgpiod_line_info; cdecl;
  p_gpiod_chip_watch_line_info = function(chip: Pgpiod_chip;
                                          offset: Cardinal) : pgpiod_line_info; cdecl;
  p_gpiod_chip_unwatch_line_info = function(chip: Pgpiod_chip;
                                            offset: dword) : longint; cdecl;
  p_gpiod_chip_get_fd = function(chip: Pgpiod_chip) : longint; cdecl;
  p_gpiod_chip_wait_info_event = function(chip: Pgpiod_chip;
                                          timeout_ns: int64_t) : longint; cdecl;
  p_gpiod_chip_read_info_event = function (chip : Pgpiod_chip) : Pgpiod_info_event; cdecl;
  p_gpiod_chip_get_line_offset_from_name = function(chip: Pgpiod_chip;
                                                    name: Pansichar) : longint; cdecl;
  p_gpiod_chip_request_lines = function(chip: pgpiod_chip;
                                        req_cfg: pgpiod_request_config;
                                        line_cfg: pgpiod_line_config) : pgpiod_line_request; cdecl;
  p_gpiod_chip_info_free = procedure(info: Pgpiod_chip_info); cdecl;
  p_gpiod_chip_info_get_name = function(info: Pgpiod_chip_info) : Pansichar; cdecl;
  p_gpiod_chip_info_get_label = function(info: Pgpiod_chip_info) : pansichar; cdecl;
  p_gpiod_chip_info_get_num_lines = function(info: Pgpiod_chip_info) : csize_t; cdecl;
  p_gpiod_line_info_free = procedure(info: pgpiod_line_info); cdecl;
  p_gpiod_line_info_copy = function(info: pgpiod_line_info) : pgpiod_line_info; cdecl;
  p_gpiod_line_info_get_offset = function(info: Pgpiod_line_info) : dword; cdecl;
  p_gpiod_line_info_get_name = function(info: Pgpiod_line_info) : PAnsichar; cdecl;
  p_gpiod_line_info_is_used = function(info: Pgpiod_line_info) : bool; cdecl;
  p_gpiod_line_info_get_consumer = function(info: Pgpiod_line_info) : pansichar; cdecl;
  p_gpiod_line_info_get_direction = function(info: pgpiod_line_info) : gpiod_line_direction; cdecl;
  p_gpiod_line_info_get_edge_detection = function(info: pgpiod_line_info) : gpiod_line_edge; cdecl;
  p_gpiod_line_info_get_bias = function(info: pgpiod_line_info) : gpiod_line_bias; cdecl;
  p_gpiod_line_info_get_drive = function(info: pgpiod_line_info) : gpiod_line_drive; cdecl;
  p_gpiod_line_info_is_active_low = function(info: Pgpiod_line_info) : bool; cdecl;
  p_gpiod_line_info_is_debounced = function(info: Pgpiod_line_info) : bool; cdecl;
  p_gpiod_line_info_get_debounce_period_us = function(info: Pgpiod_line_info) : dword; cdecl;
  p_gpiod_line_info_get_event_clock = function(info: pgpiod_line_info) : gpiod_line_clock; cdecl;
  p_gpiod_info_event_free = procedure(event:Pgpiod_info_event); cdecl;
  p_gpiod_info_event_get_event_type = function(event: pgpiod_info_event) : gpiod_info_event_type; cdecl;
  p_gpiod_info_event_get_timestamp_ns = function(event: Pgpiod_info_event) : uint64_t; cdecl;
  p_gpiod_info_event_get_line_info = function(event: pgpiod_info_event) : pgpiod_line_info; cdecl;
  p_gpiod_line_settings_new = function() : pgpiod_line_settings; cdecl;
  p_gpiod_line_settings_free = procedure(settings: Pgpiod_line_settings); cdecl;
  p_gpiod_line_settings_reset = procedure(settings: Pgpiod_line_settings); cdecl;
  p_gpiod_line_settings_copy = function(settings: pgpiod_line_settings) : pgpiod_line_settings; cdecl;
  p_gpiod_line_settings_set_direction = function(settings: Pgpiod_line_settings;
                                                 direction: gpiod_line_direction) : longint; cdecl;
  p_gpiod_line_settings_get_direction = function(settings: pgpiod_line_settings) : gpiod_line_direction; cdecl;
  p_gpiod_line_settings_set_edge_detection = function(settings: Pgpiod_line_settings;
                                                      edge: gpiod_line_edge) : longint; cdecl;
  p_gpiod_line_settings_get_edge_detection = function(settings: pgpiod_line_settings) : gpiod_line_edge; cdecl;
  p_gpiod_line_settings_set_bias = function(settings: Pgpiod_line_settings;
                                            bias: gpiod_line_bias) : longint; cdecl;
  p_gpiod_line_settings_get_bias = function(settings: pgpiod_line_settings) : gpiod_line_bias; cdecl;
  p_gpiod_line_settings_set_drive = function(settings: Pgpiod_line_settings;
                                             drive: gpiod_line_drive) : longint; cdecl;
  p_gpiod_line_settings_get_drive = function(settings: Pgpiod_line_settings) : gpiod_line_drive; cdecl;
  p_gpiod_line_settings_set_active_low = procedure(settings: Pgpiod_line_settings;
                                                   active_low: bool); cdecl;
  p_gpiod_line_settings_get_active_low = function(settings: Pgpiod_line_settings) : bool; cdecl;
  p_gpiod_line_settings_set_debounce_period_us = procedure(settings: Pgpiod_line_settings;
                                                           period: dword); cdecl;
  p_gpiod_line_settings_get_debounce_period_us = function(settings: Pgpiod_line_settings) : dword; cdecl;
  p_gpiod_line_settings_set_event_clock = function(settings: Pgpiod_line_settings;
                                                   event_clock: gpiod_line_clock) : longint; cdecl;
  p_gpiod_line_settings_get_event_clock = function(settings: Pgpiod_line_settings) : gpiod_line_clock; cdecl;
  p_gpiod_line_settings_set_output_value = function(settings: Pgpiod_line_settings;
                                                    value: gpiod_line_value) : longint; cdecl;
  p_gpiod_line_settings_get_output_value = function(settings: Pgpiod_line_settings) : gpiod_line_value; cdecl;
  p_gpiod_line_config_new = function() : pgpiod_line_config; cdecl;
  p_gpiod_line_config_free = procedure(config: Pgpiod_line_config); cdecl;
  p_gpiod_line_config_reset = procedure(config: Pgpiod_line_config); cdecl;
  p_gpiod_line_config_add_line_settings = function(config: Pgpiod_line_config;
                                                   offsets: Pdword;
                                                   num_offsets: csize_t;
                                                   settings: Pgpiod_line_settings) : longint; cdecl;
  p_gpiod_line_config_get_line_settings = function(config: pgpiod_line_config;
                                                   offset: cardinal) : pgpiod_line_settings; cdecl;
  p_gpiod_line_config_set_output_values = function(config: Pgpiod_line_config;
                                                   values: Pgpiod_line_value;
                                                   num_values: csize_t) : longint; cdecl;
  p_gpiod_line_config_get_num_configured_offsets = function(config: Pgpiod_line_config) : csize_t; cdecl;
  p_gpiod_line_config_get_configured_offsets = function(config: Pgpiod_line_config;
                                                        offsets: Pdword;
                                                        max_offsets: csize_t) : csize_t; cdecl;
  p_gpiod_request_config_new = function() : pgpiod_request_config; cdecl;
  p_gpiod_request_config_free = procedure(config: Pgpiod_request_config); cdecl;
  p_gpiod_request_config_set_consumer = procedure(config: Pgpiod_request_config;
                                                  consumer: Pansichar); cdecl;
  p_gpiod_request_config_get_consumer = function(config: Pgpiod_request_config) : pansichar; cdecl;
  p_gpiod_request_config_set_event_buffer_size = procedure(config: Pgpiod_request_config;
                                                           event_buffer_size: csize_t); cdecl;
  p_gpiod_request_config_get_event_buffer_size = function(config: Pgpiod_request_config) : csize_t; cdecl;
  p_gpiod_line_request_release = procedure(request: Pgpiod_line_request); cdecl;
  p_gpiod_line_request_get_chip_name = function(request: Pgpiod_line_request) : pansichar; cdecl;
  p_gpiod_line_request_get_num_requested_lines = function(request: Pgpiod_line_request) : csize_t; cdecl;
  p_gpiod_line_request_get_requested_offsets = function(request: Pgpiod_line_request;
                                                        offsets: Pdword;
                                                        max_offsets: csize_t) : csize_t; cdecl;
  p_gpiod_line_request_get_value = function(request: pgpiod_line_request;
                                            offset: Cardinal) : gpiod_line_value; cdecl;
  p_gpiod_line_request_get_values_subset = function(request: Pgpiod_line_request;
                                                    num_values: csize_t;
                                                    offsets: Pdword;
                                                    values: Pgpiod_line_value) : longint; cdecl;
  p_gpiod_line_request_get_values = function(request: Pgpiod_line_request;
                                             values: Pgpiod_line_value) : longint; cdecl;
  p_gpiod_line_request_set_value = function(request: Pgpiod_line_request;
                                            offset: dword;
                                            value: gpiod_line_value) : longint; cdecl;
  p_gpiod_line_request_set_values_subset = function(request: Pgpiod_line_request;
                                                    num_values: csize_t;
                                                    offsets: Pdword;
                                                    values: Pgpiod_line_value) : longint; cdecl;
  p_gpiod_line_request_set_values = function(request: Pgpiod_line_request;
                                             values: Pgpiod_line_value) : longint; cdecl;
  p_gpiod_line_request_reconfigure_lines = function(request: Pgpiod_line_request;
                                                    config: Pgpiod_line_config) : longint; cdecl;
  p_gpiod_line_request_get_fd = function(request: Pgpiod_line_request) : longint; cdecl;
  p_gpiod_line_request_wait_edge_events = function(request: Pgpiod_line_request;
                                                   timeout_ns: int64_t) : longint; cdecl;
  p_gpiod_line_request_read_edge_events = function(request: Pgpiod_line_request;
                                                   buffer: Pgpiod_edge_event_buffer;
                                                   max_events: csize_t) : longint; cdecl;
  p_gpiod_edge_event_free = procedure(event: pgpiod_edge_event); cdecl;
  p_gpiod_edge_event_copy = function(event: pgpiod_edge_event) : pgpiod_edge_event; cdecl;
  p_gpiod_edge_event_get_event_type = function(event: pgpiod_edge_event) : gpiod_edge_event_type; cdecl;
  p_gpiod_edge_event_get_timestamp_ns = function(event: Pgpiod_edge_event) : uint64_t; cdecl;
  p_gpiod_edge_event_get_line_offset = function(event: Pgpiod_edge_event) : dword; cdecl;
  p_gpiod_edge_event_get_global_seqno = function(event: Pgpiod_edge_event) : dword; cdecl;
  p_gpiod_edge_event_get_line_seqno = function(event: Pgpiod_edge_event) : dword; cdecl;
  p_gpiod_edge_event_buffer_new = function(capacity: csize_t) : pgpiod_edge_event_buffer; cdecl;
  p_gpiod_edge_event_buffer_get_capacity = function(buffer: Pgpiod_edge_event_buffer) : csize_t; cdecl;
  p_gpiod_edge_event_buffer_free = procedure(buffer: Pgpiod_edge_event_buffer); cdecl;
  p_gpiod_edge_event_buffer_get_event = function(buffer: pgpiod_edge_event_buffer;
                                                 index: Cardinal) : pgpiod_edge_event; cdecl;
  p_gpiod_edge_event_buffer_get_num_events = function(buffer: Pgpiod_edge_event_buffer) : csize_t; cdecl;
  p_gpiod_is_gpiochip_device = function(path: Pansichar) : bool; cdecl;
  p_gpiod_api_version = function() : PAnsiChar; cdecl;

var

  _gpiod_chip_open : p_gpiod_chip_open = nil;
  _gpiod_chip_close : p_gpiod_chip_close = nil;
  _gpiod_chip_get_info : p_gpiod_chip_get_info = nil;
  _gpiod_chip_get_path : p_gpiod_chip_get_path = nil;
  _gpiod_chip_get_line_info : p_gpiod_chip_get_line_info = nil;
  _gpiod_chip_watch_line_info : p_gpiod_chip_watch_line_info = nil;
  _gpiod_chip_unwatch_line_info : p_gpiod_chip_unwatch_line_info = nil;
  _gpiod_chip_get_fd : p_gpiod_chip_get_fd = nil;
  _gpiod_chip_wait_info_event : p_gpiod_chip_wait_info_event = nil;
  _gpiod_chip_read_info_event : p_gpiod_chip_read_info_event = nil;
  _gpiod_chip_get_line_offset_from_name : p_gpiod_chip_get_line_offset_from_name = nil;
  _gpiod_chip_request_lines : p_gpiod_chip_request_lines = nil;
  _gpiod_chip_info_free : p_gpiod_chip_info_free = nil;
  _gpiod_chip_info_get_name : p_gpiod_chip_info_get_name = nil;
  _gpiod_chip_info_get_label : p_gpiod_chip_info_get_label = nil;
  _gpiod_chip_info_get_num_lines : p_gpiod_chip_info_get_num_lines = nil;
  _gpiod_line_info_free : p_gpiod_line_info_free = nil;
  _gpiod_line_info_copy : p_gpiod_line_info_copy = nil;
  _gpiod_line_info_get_offset : p_gpiod_line_info_get_offset = nil;
  _gpiod_line_info_get_name : p_gpiod_line_info_get_name = nil;
  _gpiod_line_info_is_used : p_gpiod_line_info_is_used = nil;
  _gpiod_line_info_get_consumer : p_gpiod_line_info_get_consumer = nil;
  _gpiod_line_info_get_direction : p_gpiod_line_info_get_direction = nil;
  _gpiod_line_info_get_edge_detection : p_gpiod_line_info_get_edge_detection = nil;
  _gpiod_line_info_get_bias : p_gpiod_line_info_get_bias = nil;
  _gpiod_line_info_get_drive : p_gpiod_line_info_get_drive = nil;
  _gpiod_line_info_is_active_low : p_gpiod_line_info_is_active_low = nil;
  _gpiod_line_info_is_debounced : p_gpiod_line_info_is_debounced = nil;
  _gpiod_line_info_get_debounce_period_us : p_gpiod_line_info_get_debounce_period_us = nil;
  _gpiod_line_info_get_event_clock : p_gpiod_line_info_get_event_clock = nil;
  _gpiod_info_event_free : p_gpiod_info_event_free = nil;
  _gpiod_info_event_get_event_type : p_gpiod_info_event_get_event_type = nil;
  _gpiod_info_event_get_timestamp_ns : p_gpiod_info_event_get_timestamp_ns = nil;
  _gpiod_info_event_get_line_info : p_gpiod_info_event_get_line_info = nil;
  _gpiod_line_settings_new : p_gpiod_line_settings_new = nil;
  _gpiod_line_settings_free : p_gpiod_line_settings_free = nil;
  _gpiod_line_settings_reset : p_gpiod_line_settings_reset = nil;
  _gpiod_line_settings_copy : p_gpiod_line_settings_copy = nil;
  _gpiod_line_settings_set_direction : p_gpiod_line_settings_set_direction = nil;
  _gpiod_line_settings_get_direction : p_gpiod_line_settings_get_direction = nil;
  _gpiod_line_settings_set_edge_detection : p_gpiod_line_settings_set_edge_detection = nil;
  _gpiod_line_settings_get_edge_detection : p_gpiod_line_settings_get_edge_detection = nil;
  _gpiod_line_settings_set_bias : p_gpiod_line_settings_set_bias = nil;
  _gpiod_line_settings_get_bias : p_gpiod_line_settings_get_bias = nil;
  _gpiod_line_settings_set_drive : p_gpiod_line_settings_set_drive = nil;
  _gpiod_line_settings_get_drive : p_gpiod_line_settings_get_drive = nil;
  _gpiod_line_settings_set_active_low : p_gpiod_line_settings_set_active_low = nil;
  _gpiod_line_settings_get_active_low : p_gpiod_line_settings_get_active_low = nil;
  _gpiod_line_settings_set_debounce_period_us : p_gpiod_line_settings_set_debounce_period_us = nil;
  _gpiod_line_settings_get_debounce_period_us : p_gpiod_line_settings_get_debounce_period_us = nil;
  _gpiod_line_settings_set_event_clock : p_gpiod_line_settings_set_event_clock = nil;
  _gpiod_line_settings_get_event_clock : p_gpiod_line_settings_get_event_clock = nil;
  _gpiod_line_settings_set_output_value : p_gpiod_line_settings_set_output_value = nil;
  _gpiod_line_settings_get_output_value : p_gpiod_line_settings_get_output_value = nil;
  _gpiod_line_config_new : p_gpiod_line_config_new = nil;
  _gpiod_line_config_free : p_gpiod_line_config_free = nil;
  _gpiod_line_config_reset : p_gpiod_line_config_reset = nil;
  _gpiod_line_config_add_line_settings : p_gpiod_line_config_add_line_settings = nil;
  _gpiod_line_config_get_line_settings : p_gpiod_line_config_get_line_settings = nil;
  _gpiod_line_config_set_output_values : p_gpiod_line_config_set_output_values = nil;
  _gpiod_line_config_get_num_configured_offsets : p_gpiod_line_config_get_num_configured_offsets = nil;
  _gpiod_line_config_get_configured_offsets : p_gpiod_line_config_get_configured_offsets = nil;
  _gpiod_request_config_new : p_gpiod_request_config_new = nil;
  _gpiod_request_config_free : p_gpiod_request_config_free = nil;
  _gpiod_request_config_set_consumer : p_gpiod_request_config_set_consumer = nil;
  _gpiod_request_config_get_consumer : p_gpiod_request_config_get_consumer = nil;
  _gpiod_request_config_set_event_buffer_size : p_gpiod_request_config_set_event_buffer_size = nil;
  _gpiod_request_config_get_event_buffer_size : p_gpiod_request_config_get_event_buffer_size = nil;
  _gpiod_line_request_release : p_gpiod_line_request_release = nil;
  _gpiod_line_request_get_chip_name : p_gpiod_line_request_get_chip_name = nil;
  _gpiod_line_request_get_num_requested_lines : p_gpiod_line_request_get_num_requested_lines = nil;
  _gpiod_line_request_get_requested_offsets : p_gpiod_line_request_get_requested_offsets = nil;
  _gpiod_line_request_get_value : p_gpiod_line_request_get_value = nil;
  _gpiod_line_request_get_values_subset : p_gpiod_line_request_get_values_subset = nil;
  _gpiod_line_request_get_values : p_gpiod_line_request_get_values = nil;
  _gpiod_line_request_set_value : p_gpiod_line_request_set_value = nil;
  _gpiod_line_request_set_values_subset : p_gpiod_line_request_set_values_subset = nil;
  _gpiod_line_request_set_values : p_gpiod_line_request_set_values = nil;
  _gpiod_line_request_reconfigure_lines : p_gpiod_line_request_reconfigure_lines = nil;
  _gpiod_line_request_get_fd : p_gpiod_line_request_get_fd = nil;
  _gpiod_line_request_wait_edge_events : p_gpiod_line_request_wait_edge_events = nil;
  _gpiod_line_request_read_edge_events : p_gpiod_line_request_read_edge_events = nil;
  _gpiod_edge_event_free : p_gpiod_edge_event_free = nil;
  _gpiod_edge_event_copy : p_gpiod_edge_event_copy = nil;
  _gpiod_edge_event_get_event_type : p_gpiod_edge_event_get_event_type = nil;
  _gpiod_edge_event_get_timestamp_ns : p_gpiod_edge_event_get_timestamp_ns = nil;
  _gpiod_edge_event_get_line_offset : p_gpiod_edge_event_get_line_offset = nil;
  _gpiod_edge_event_get_global_seqno : p_gpiod_edge_event_get_global_seqno = nil;
  _gpiod_edge_event_get_line_seqno : p_gpiod_edge_event_get_line_seqno = nil;
  _gpiod_edge_event_buffer_new : p_gpiod_edge_event_buffer_new = nil;
  _gpiod_edge_event_buffer_get_capacity : p_gpiod_edge_event_buffer_get_capacity = nil;
  _gpiod_edge_event_buffer_free : p_gpiod_edge_event_buffer_free = nil;
  _gpiod_edge_event_buffer_get_event : p_gpiod_edge_event_buffer_get_event = nil;
  _gpiod_edge_event_buffer_get_num_events : p_gpiod_edge_event_buffer_get_num_events = nil;
  _gpiod_is_gpiochip_device : p_gpiod_is_gpiochip_device = nil;
  _gpiod_api_version : p_gpiod_api_version = nil;

{$IFNDEF WINDOWS}
{ Try to load all library versions until you find or run out }
procedure LoadLibUnix(const aLibs : Array of String);
var i : integer;
begin
  for i := 0 to High(aLibs) do
  begin
    gpiod2xLib[i] := LoadLibrary(aLibs[i]);
  end;
end;

{$ELSE WINDOWS}
procedure LoadLibsWin(const aLibs : Array of String);
var i : integer;
begin
  for i := 0 to High(aLibs) do
  begin
    gpiod2xLib[i] := LoadLibrary(aLibs[i]);
  end;
end;

{$ENDIF WINDOWS}

function Isgpiod2xloaded: boolean;
begin
  Result := gpiod2xloaded;
end;

procedure UnloadLibraries;
var i : integer;
begin
  gpiod2xloaded := False;
  for i := 0 to High(gpiod2xLib) do
  if gpiod2xLib[i] <> NilHandle then
  begin
    FreeLibrary(gpiod2xLib[i]);
    gpiod2xLib[i] := NilHandle;
  end;
end;

function LoadLibraries(const aLibs : Array of String): boolean;
var i : integer;
begin
  SetLength(gpiod2xLib, Length(aLibs));
  Result := False;
  {$IFDEF WINDOWS}
  LoadLibsWin(aLibs);
  {$ELSE}
  LoadLibUnix(aLibs);
  {$ENDIF}
  for i := 0 to High(aLibs) do
  if gpiod2xLib[i] <> NilHandle then
     Result := true;
end;

function GetProcAddr(const module: Array of HModule; const ProcName: string): Pointer;
var i : integer;
begin
  for i := Low(module) to High(module) do 
  if module[i] <> NilHandle then 
  begin
    Result := GetProcAddress(module[i], PChar(ProcName));
    if Assigned(Result) then Exit;
  end;
end;

procedure Loadgpiod2xEntryPoints;
begin
  _gpiod_chip_open := p_gpiod_chip_open(GetProcAddr(gpiod2xLib, 'gpiod_chip_open'));
  _gpiod_chip_close := p_gpiod_chip_close(GetProcAddr(gpiod2xLib, 'gpiod_chip_close'));
  _gpiod_chip_get_info := p_gpiod_chip_get_info(GetProcAddr(gpiod2xLib, 'gpiod_chip_get_info'));
  _gpiod_chip_get_path := p_gpiod_chip_get_path(GetProcAddr(gpiod2xLib, 'gpiod_chip_get_path'));
  _gpiod_chip_get_line_info := p_gpiod_chip_get_line_info(GetProcAddr(gpiod2xLib, 'gpiod_chip_get_line_info'));
  _gpiod_chip_watch_line_info := p_gpiod_chip_watch_line_info(GetProcAddr(gpiod2xLib, 'gpiod_chip_watch_line_info'));
  _gpiod_chip_unwatch_line_info := p_gpiod_chip_unwatch_line_info(GetProcAddr(gpiod2xLib, 'gpiod_chip_unwatch_line_info'));
  _gpiod_chip_get_fd := p_gpiod_chip_get_fd(GetProcAddr(gpiod2xLib, 'gpiod_chip_get_fd'));
  _gpiod_chip_wait_info_event := p_gpiod_chip_wait_info_event(GetProcAddr(gpiod2xLib, 'gpiod_chip_wait_info_event'));
  _gpiod_chip_read_info_event := p_gpiod_chip_read_info_event(GetProcAddr(gpiod2xLib, 'gpiod_chip_read_info_event'));
  _gpiod_chip_get_line_offset_from_name := p_gpiod_chip_get_line_offset_from_name(GetProcAddr(gpiod2xLib, 'gpiod_chip_get_line_offset_from_name'));
  _gpiod_chip_request_lines := p_gpiod_chip_request_lines(GetProcAddr(gpiod2xLib, 'gpiod_chip_request_lines'));
  _gpiod_chip_info_free := p_gpiod_chip_info_free(GetProcAddr(gpiod2xLib, 'gpiod_chip_info_free'));
  _gpiod_chip_info_get_name := p_gpiod_chip_info_get_name(GetProcAddr(gpiod2xLib, 'gpiod_chip_info_get_name'));
  _gpiod_chip_info_get_label := p_gpiod_chip_info_get_label(GetProcAddr(gpiod2xLib, 'gpiod_chip_info_get_label'));
  _gpiod_chip_info_get_num_lines := p_gpiod_chip_info_get_num_lines(GetProcAddr(gpiod2xLib, 'gpiod_chip_info_get_num_lines'));
  _gpiod_line_info_free := p_gpiod_line_info_free(GetProcAddr(gpiod2xLib, 'gpiod_line_info_free'));
  _gpiod_line_info_copy := p_gpiod_line_info_copy(GetProcAddr(gpiod2xLib, 'gpiod_line_info_copy'));
  _gpiod_line_info_get_offset := p_gpiod_line_info_get_offset(GetProcAddr(gpiod2xLib, 'gpiod_line_info_get_offset'));
  _gpiod_line_info_get_name := p_gpiod_line_info_get_name(GetProcAddr(gpiod2xLib, 'gpiod_line_info_get_name'));
  _gpiod_line_info_is_used := p_gpiod_line_info_is_used(GetProcAddr(gpiod2xLib, 'gpiod_line_info_is_used'));
  _gpiod_line_info_get_consumer := p_gpiod_line_info_get_consumer(GetProcAddr(gpiod2xLib, 'gpiod_line_info_get_consumer'));
  _gpiod_line_info_get_direction := p_gpiod_line_info_get_direction(GetProcAddr(gpiod2xLib, 'gpiod_line_info_get_direction'));
  _gpiod_line_info_get_edge_detection := p_gpiod_line_info_get_edge_detection(GetProcAddr(gpiod2xLib, 'gpiod_line_info_get_edge_detection'));
  _gpiod_line_info_get_bias := p_gpiod_line_info_get_bias(GetProcAddr(gpiod2xLib, 'gpiod_line_info_get_bias'));
  _gpiod_line_info_get_drive := p_gpiod_line_info_get_drive(GetProcAddr(gpiod2xLib, 'gpiod_line_info_get_drive'));
  _gpiod_line_info_is_active_low := p_gpiod_line_info_is_active_low(GetProcAddr(gpiod2xLib, 'gpiod_line_info_is_active_low'));
  _gpiod_line_info_is_debounced := p_gpiod_line_info_is_debounced(GetProcAddr(gpiod2xLib, 'gpiod_line_info_is_debounced'));
  _gpiod_line_info_get_debounce_period_us := p_gpiod_line_info_get_debounce_period_us(GetProcAddr(gpiod2xLib, 'gpiod_line_info_get_debounce_period_us'));
  _gpiod_line_info_get_event_clock := p_gpiod_line_info_get_event_clock(GetProcAddr(gpiod2xLib, 'gpiod_line_info_get_event_clock'));
  _gpiod_info_event_free := p_gpiod_info_event_free(GetProcAddr(gpiod2xLib, 'gpiod_info_event_free'));
  _gpiod_info_event_get_event_type := p_gpiod_info_event_get_event_type(GetProcAddr(gpiod2xLib, 'gpiod_info_event_get_event_type'));
  _gpiod_info_event_get_timestamp_ns := p_gpiod_info_event_get_timestamp_ns(GetProcAddr(gpiod2xLib, 'gpiod_info_event_get_timestamp_ns'));
  _gpiod_info_event_get_line_info := p_gpiod_info_event_get_line_info(GetProcAddr(gpiod2xLib, 'gpiod_info_event_get_line_info'));
  _gpiod_line_settings_new := p_gpiod_line_settings_new(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_new'));
  _gpiod_line_settings_free := p_gpiod_line_settings_free(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_free'));
  _gpiod_line_settings_reset := p_gpiod_line_settings_reset(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_reset'));
  _gpiod_line_settings_copy := p_gpiod_line_settings_copy(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_copy'));
  _gpiod_line_settings_set_direction := p_gpiod_line_settings_set_direction(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_set_direction'));
  _gpiod_line_settings_get_direction := p_gpiod_line_settings_get_direction(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_get_direction'));
  _gpiod_line_settings_set_edge_detection := p_gpiod_line_settings_set_edge_detection(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_set_edge_detection'));
  _gpiod_line_settings_get_edge_detection := p_gpiod_line_settings_get_edge_detection(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_get_edge_detection'));
  _gpiod_line_settings_set_bias := p_gpiod_line_settings_set_bias(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_set_bias'));
  _gpiod_line_settings_get_bias := p_gpiod_line_settings_get_bias(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_get_bias'));
  _gpiod_line_settings_set_drive := p_gpiod_line_settings_set_drive(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_set_drive'));
  _gpiod_line_settings_get_drive := p_gpiod_line_settings_get_drive(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_get_drive'));
  _gpiod_line_settings_set_active_low := p_gpiod_line_settings_set_active_low(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_set_active_low'));
  _gpiod_line_settings_get_active_low := p_gpiod_line_settings_get_active_low(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_get_active_low'));
  _gpiod_line_settings_set_debounce_period_us := p_gpiod_line_settings_set_debounce_period_us(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_set_debounce_period_us'));
  _gpiod_line_settings_get_debounce_period_us := p_gpiod_line_settings_get_debounce_period_us(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_get_debounce_period_us'));
  _gpiod_line_settings_set_event_clock := p_gpiod_line_settings_set_event_clock(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_set_event_clock'));
  _gpiod_line_settings_get_event_clock := p_gpiod_line_settings_get_event_clock(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_get_event_clock'));
  _gpiod_line_settings_set_output_value := p_gpiod_line_settings_set_output_value(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_set_output_value'));
  _gpiod_line_settings_get_output_value := p_gpiod_line_settings_get_output_value(GetProcAddr(gpiod2xLib, 'gpiod_line_settings_get_output_value'));
  _gpiod_line_config_new := p_gpiod_line_config_new(GetProcAddr(gpiod2xLib, 'gpiod_line_config_new'));
  _gpiod_line_config_free := p_gpiod_line_config_free(GetProcAddr(gpiod2xLib, 'gpiod_line_config_free'));
  _gpiod_line_config_reset := p_gpiod_line_config_reset(GetProcAddr(gpiod2xLib, 'gpiod_line_config_reset'));
  _gpiod_line_config_add_line_settings := p_gpiod_line_config_add_line_settings(GetProcAddr(gpiod2xLib, 'gpiod_line_config_add_line_settings'));
  _gpiod_line_config_get_line_settings := p_gpiod_line_config_get_line_settings(GetProcAddr(gpiod2xLib, 'gpiod_line_config_get_line_settings'));
  _gpiod_line_config_set_output_values := p_gpiod_line_config_set_output_values(GetProcAddr(gpiod2xLib, 'gpiod_line_config_set_output_values'));
  _gpiod_line_config_get_num_configured_offsets := p_gpiod_line_config_get_num_configured_offsets(GetProcAddr(gpiod2xLib, 'gpiod_line_config_get_num_configured_offsets'));
  _gpiod_line_config_get_configured_offsets := p_gpiod_line_config_get_configured_offsets(GetProcAddr(gpiod2xLib, 'gpiod_line_config_get_configured_offsets'));
  _gpiod_request_config_new := p_gpiod_request_config_new(GetProcAddr(gpiod2xLib, 'gpiod_request_config_new'));
  _gpiod_request_config_free := p_gpiod_request_config_free(GetProcAddr(gpiod2xLib, 'gpiod_request_config_free'));
  _gpiod_request_config_set_consumer := p_gpiod_request_config_set_consumer(GetProcAddr(gpiod2xLib, 'gpiod_request_config_set_consumer'));
  _gpiod_request_config_get_consumer := p_gpiod_request_config_get_consumer(GetProcAddr(gpiod2xLib, 'gpiod_request_config_get_consumer'));
  _gpiod_request_config_set_event_buffer_size := p_gpiod_request_config_set_event_buffer_size(GetProcAddr(gpiod2xLib, 'gpiod_request_config_set_event_buffer_size'));
  _gpiod_request_config_get_event_buffer_size := p_gpiod_request_config_get_event_buffer_size(GetProcAddr(gpiod2xLib, 'gpiod_request_config_get_event_buffer_size'));
  _gpiod_line_request_release := p_gpiod_line_request_release(GetProcAddr(gpiod2xLib, 'gpiod_line_request_release'));
  _gpiod_line_request_get_chip_name := p_gpiod_line_request_get_chip_name(GetProcAddr(gpiod2xLib, 'gpiod_line_request_get_chip_name'));
  _gpiod_line_request_get_num_requested_lines := p_gpiod_line_request_get_num_requested_lines(GetProcAddr(gpiod2xLib, 'gpiod_line_request_get_num_requested_lines'));
  _gpiod_line_request_get_requested_offsets := p_gpiod_line_request_get_requested_offsets(GetProcAddr(gpiod2xLib, 'gpiod_line_request_get_requested_offsets'));
  _gpiod_line_request_get_value := p_gpiod_line_request_get_value(GetProcAddr(gpiod2xLib, 'gpiod_line_request_get_value'));
  _gpiod_line_request_get_values_subset := p_gpiod_line_request_get_values_subset(GetProcAddr(gpiod2xLib, 'gpiod_line_request_get_values_subset'));
  _gpiod_line_request_get_values := p_gpiod_line_request_get_values(GetProcAddr(gpiod2xLib, 'gpiod_line_request_get_values'));
  _gpiod_line_request_set_value := p_gpiod_line_request_set_value(GetProcAddr(gpiod2xLib, 'gpiod_line_request_set_value'));
  _gpiod_line_request_set_values_subset := p_gpiod_line_request_set_values_subset(GetProcAddr(gpiod2xLib, 'gpiod_line_request_set_values_subset'));
  _gpiod_line_request_set_values := p_gpiod_line_request_set_values(GetProcAddr(gpiod2xLib, 'gpiod_line_request_set_values'));
  _gpiod_line_request_reconfigure_lines := p_gpiod_line_request_reconfigure_lines(GetProcAddr(gpiod2xLib, 'gpiod_line_request_reconfigure_lines'));
  _gpiod_line_request_get_fd := p_gpiod_line_request_get_fd(GetProcAddr(gpiod2xLib, 'gpiod_line_request_get_fd'));
  _gpiod_line_request_wait_edge_events := p_gpiod_line_request_wait_edge_events(GetProcAddr(gpiod2xLib, 'gpiod_line_request_wait_edge_events'));
  _gpiod_line_request_read_edge_events := p_gpiod_line_request_read_edge_events(GetProcAddr(gpiod2xLib, 'gpiod_line_request_read_edge_events'));
  _gpiod_edge_event_free := p_gpiod_edge_event_free(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_free'));
  _gpiod_edge_event_copy := p_gpiod_edge_event_copy(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_copy'));
  _gpiod_edge_event_get_event_type := p_gpiod_edge_event_get_event_type(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_get_event_type'));
  _gpiod_edge_event_get_timestamp_ns := p_gpiod_edge_event_get_timestamp_ns(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_get_timestamp_ns'));
  _gpiod_edge_event_get_line_offset := p_gpiod_edge_event_get_line_offset(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_get_line_offset'));
  _gpiod_edge_event_get_global_seqno := p_gpiod_edge_event_get_global_seqno(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_get_global_seqno'));
  _gpiod_edge_event_get_line_seqno := p_gpiod_edge_event_get_line_seqno(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_get_line_seqno'));
  _gpiod_edge_event_buffer_new := p_gpiod_edge_event_buffer_new(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_buffer_new'));
  _gpiod_edge_event_buffer_get_capacity := p_gpiod_edge_event_buffer_get_capacity(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_buffer_get_capacity'));
  _gpiod_edge_event_buffer_free := p_gpiod_edge_event_buffer_free(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_buffer_free'));
  _gpiod_edge_event_buffer_get_event := p_gpiod_edge_event_buffer_get_event(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_buffer_get_event'));
  _gpiod_edge_event_buffer_get_num_events := p_gpiod_edge_event_buffer_get_num_events(GetProcAddr(gpiod2xLib, 'gpiod_edge_event_buffer_get_num_events'));
  _gpiod_is_gpiochip_device := p_gpiod_is_gpiochip_device(GetProcAddr(gpiod2xLib, 'gpiod_is_gpiochip_device'));
  _gpiod_api_version := p_gpiod_api_version(GetProcAddr(gpiod2xLib, 'gpiod_api_version'));
end;

procedure Cleargpiod2xEntryPoints;
begin
  _gpiod_chip_open := nil;
  _gpiod_chip_close := nil;
  _gpiod_chip_get_info := nil;
  _gpiod_chip_get_path := nil;
  _gpiod_chip_get_line_info := nil;
  _gpiod_chip_watch_line_info := nil;
  _gpiod_chip_unwatch_line_info := nil;
  _gpiod_chip_get_fd := nil;
  _gpiod_chip_wait_info_event := nil;
  _gpiod_chip_get_line_offset_from_name := nil;
  _gpiod_chip_request_lines := nil;
  _gpiod_chip_info_free := nil;
  _gpiod_chip_info_get_name := nil;
  _gpiod_chip_info_get_label := nil;
  _gpiod_chip_info_get_num_lines := nil;
  _gpiod_line_info_free := nil;
  _gpiod_line_info_copy := nil;
  _gpiod_line_info_get_offset := nil;
  _gpiod_line_info_get_name := nil;
  _gpiod_line_info_is_used := nil;
  _gpiod_line_info_get_consumer := nil;
  _gpiod_line_info_get_direction := nil;
  _gpiod_line_info_get_edge_detection := nil;
  _gpiod_line_info_get_bias := nil;
  _gpiod_line_info_get_drive := nil;
  _gpiod_line_info_is_active_low := nil;
  _gpiod_line_info_is_debounced := nil;
  _gpiod_line_info_get_debounce_period_us := nil;
  _gpiod_line_info_get_event_clock := nil;
  _gpiod_info_event_free := nil;
  _gpiod_info_event_get_event_type := nil;
  _gpiod_info_event_get_timestamp_ns := nil;
  _gpiod_info_event_get_line_info := nil;
  _gpiod_line_settings_new := nil;
  _gpiod_line_settings_free := nil;
  _gpiod_line_settings_reset := nil;
  _gpiod_line_settings_copy := nil;
  _gpiod_line_settings_set_direction := nil;
  _gpiod_line_settings_get_direction := nil;
  _gpiod_line_settings_set_edge_detection := nil;
  _gpiod_line_settings_get_edge_detection := nil;
  _gpiod_line_settings_set_bias := nil;
  _gpiod_line_settings_get_bias := nil;
  _gpiod_line_settings_set_drive := nil;
  _gpiod_line_settings_get_drive := nil;
  _gpiod_line_settings_set_active_low := nil;
  _gpiod_line_settings_get_active_low := nil;
  _gpiod_line_settings_set_debounce_period_us := nil;
  _gpiod_line_settings_get_debounce_period_us := nil;
  _gpiod_line_settings_set_event_clock := nil;
  _gpiod_line_settings_get_event_clock := nil;
  _gpiod_line_settings_set_output_value := nil;
  _gpiod_line_settings_get_output_value := nil;
  _gpiod_line_config_new := nil;
  _gpiod_line_config_free := nil;
  _gpiod_line_config_reset := nil;
  _gpiod_line_config_add_line_settings := nil;
  _gpiod_line_config_get_line_settings := nil;
  _gpiod_line_config_set_output_values := nil;
  _gpiod_line_config_get_num_configured_offsets := nil;
  _gpiod_line_config_get_configured_offsets := nil;
  _gpiod_request_config_new := nil;
  _gpiod_request_config_free := nil;
  _gpiod_request_config_set_consumer := nil;
  _gpiod_request_config_get_consumer := nil;
  _gpiod_request_config_set_event_buffer_size := nil;
  _gpiod_request_config_get_event_buffer_size := nil;
  _gpiod_line_request_release := nil;
  _gpiod_line_request_get_chip_name := nil;
  _gpiod_line_request_get_num_requested_lines := nil;
  _gpiod_line_request_get_requested_offsets := nil;
  _gpiod_line_request_get_value := nil;
  _gpiod_line_request_get_values_subset := nil;
  _gpiod_line_request_get_values := nil;
  _gpiod_line_request_set_value := nil;
  _gpiod_line_request_set_values_subset := nil;
  _gpiod_line_request_set_values := nil;
  _gpiod_line_request_reconfigure_lines := nil;
  _gpiod_line_request_get_fd := nil;
  _gpiod_line_request_wait_edge_events := nil;
  _gpiod_line_request_read_edge_events := nil;
  _gpiod_edge_event_free := nil;
  _gpiod_edge_event_copy := nil;
  _gpiod_edge_event_get_event_type := nil;
  _gpiod_edge_event_get_timestamp_ns := nil;
  _gpiod_edge_event_get_line_offset := nil;
  _gpiod_edge_event_get_global_seqno := nil;
  _gpiod_edge_event_get_line_seqno := nil;
  _gpiod_edge_event_buffer_new := nil;
  _gpiod_edge_event_buffer_get_capacity := nil;
  _gpiod_edge_event_buffer_free := nil;
  _gpiod_edge_event_buffer_get_event := nil;
  _gpiod_edge_event_buffer_get_num_events := nil;
  _gpiod_is_gpiochip_device := nil;
  _gpiod_api_version := nil;
end;

function Initgpiod2xInterface(const aLibs : array of String): boolean;
begin
  Result := Isgpiod2xloaded;
  if Result then
    exit;
  Result := LoadLibraries(aLibs);
  if not Result then
  begin
    UnloadLibraries;
    Exit;
  end;
  Loadgpiod2xEntryPoints;
  gpiod2xloaded := True;
  Result := True;
end;

function Destroygpiod2xInterface: boolean;
begin
  Result := not Isgpiod2xloaded;
  if Result then
    exit;
  Cleargpiod2xEntryPoints;
  UnloadLibraries;
  Result := True;
end;


function gpiod_chip_open(const path: PAnsiChar) : Pgpiod_chip;
begin
  if Assigned(_gpiod_chip_open) then
    Result := _gpiod_chip_open(path)
  else
    Result := nil;
end;

procedure gpiod_chip_close(chip : Pgpiod_chip);
begin
  if Assigned(_gpiod_chip_close) then
    _gpiod_chip_close(chip);
end;

function gpiod_chip_get_info(chip: Pgpiod_chip) : pgpiod_chip_info;
begin
  if Assigned(_gpiod_chip_get_info) then
    Result := _gpiod_chip_get_info(chip)
  else
    Result := nil;
end;

function gpiod_chip_get_path(chip: Pgpiod_chip): Pansichar;
begin
  if Assigned(_gpiod_chip_get_path) then
    Result := _gpiod_chip_get_path(chip)
  else
    Result := nil;
end;

function gpiod_chip_get_line_info(chip: Pgpiod_chip;
                                  offset: Cardinal) : pgpiod_line_info;
begin
  if Assigned(_gpiod_chip_get_line_info) then
    Result := _gpiod_chip_get_line_info(chip, offset)
  else
    Result := nil;
end;

function gpiod_chip_watch_line_info(chip: Pgpiod_chip;
                                    offset: Cardinal) : pgpiod_line_info;
begin
  if Assigned(_gpiod_chip_watch_line_info) then
    Result := _gpiod_chip_watch_line_info(chip, offset)
  else
    Result := nil;
end;

function gpiod_chip_unwatch_line_info(chip: Pgpiod_chip;
                                      offset: dword) : longint;
begin
  if Assigned(_gpiod_chip_unwatch_line_info) then
    Result := _gpiod_chip_unwatch_line_info(chip, offset)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_chip_get_fd(chip: Pgpiod_chip) : longint;
begin
  if Assigned(_gpiod_chip_get_fd) then
    Result := _gpiod_chip_get_fd(chip)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_chip_wait_info_event(chip: Pgpiod_chip;
                                    timeout_ns: int64_t) : longint;
begin
  if Assigned(_gpiod_chip_wait_info_event) then
    Result := _gpiod_chip_wait_info_event(chip, timeout_ns)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_chip_read_info_event(chip: Pgpiod_chip): Pgpiod_info_event;
begin
  if Assigned(_gpiod_chip_read_info_event) then
    Result := _gpiod_chip_read_info_event(chip)
  else
    Result := nil;
end;

function gpiod_chip_get_line_offset_from_name(chip: Pgpiod_chip;
                                              name: Pansichar) : longint;
begin
  if Assigned(_gpiod_chip_get_line_offset_from_name) then
    Result := _gpiod_chip_get_line_offset_from_name(chip, name)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_chip_request_lines(chip: pgpiod_chip;
                                  req_cfg: pgpiod_request_config;
                                  line_cfg: pgpiod_line_config) : pgpiod_line_request;
begin
  if Assigned(_gpiod_chip_request_lines) then
    Result := _gpiod_chip_request_lines(chip, req_cfg, line_cfg)
  else
    Result := nil;
end;

procedure gpiod_chip_info_free(info: Pgpiod_chip_info);
begin
  if Assigned(_gpiod_chip_info_free) then
    _gpiod_chip_info_free(info);
end;

function gpiod_chip_info_get_name(info: Pgpiod_chip_info) : Pansichar;
begin
  if Assigned(_gpiod_chip_info_get_name) then
    Result := _gpiod_chip_info_get_name(info)
  else
    Result := nil;
end;

function gpiod_chip_info_get_label(info: Pgpiod_chip_info) : pansichar;
begin
  if Assigned(_gpiod_chip_info_get_label) then
    Result := _gpiod_chip_info_get_label(info)
  else
    Result := nil;
end;

function gpiod_chip_info_get_num_lines(info: Pgpiod_chip_info) : csize_t;
begin
  if Assigned(_gpiod_chip_info_get_num_lines) then
    Result := _gpiod_chip_info_get_num_lines(info)
  else
    Result := 0;
end;

procedure gpiod_line_info_free(info: Pgpiod_line_info);
begin
  if Assigned(_gpiod_line_info_free) then
    _gpiod_line_info_free(info);
end;

function gpiod_line_info_copy(info: pgpiod_line_info) : pgpiod_line_info;
begin
  if Assigned(_gpiod_line_info_copy) then
    Result := _gpiod_line_info_copy(info)
  else
    Result := nil;
end;

function gpiod_line_info_get_offset(info: Pgpiod_line_info) : dword;
begin
  if Assigned(_gpiod_line_info_get_offset) then
    Result := _gpiod_line_info_get_offset(info)
  else
    Result := 0;
end;

function gpiod_line_info_get_name(info: Pgpiod_line_info) : PAnsichar;
begin
  if Assigned(_gpiod_line_info_get_name) then
    Result := _gpiod_line_info_get_name(info)
  else
    Result := nil;
end;

function gpiod_line_info_is_used(info: Pgpiod_line_info) : bool;
begin
  if Assigned(_gpiod_line_info_is_used) then
    Result := _gpiod_line_info_is_used(info)
  else
    Result := false;
end;

function gpiod_line_info_get_consumer(info: Pgpiod_line_info) : pansichar;
begin
  if Assigned(_gpiod_line_info_get_consumer) then
    Result := _gpiod_line_info_get_consumer(info)
  else
    Result := nil;
end;

function gpiod_line_info_get_direction(info: pgpiod_line_info) : gpiod_line_direction;
begin
  if Assigned(_gpiod_line_info_get_direction) then
    Result := _gpiod_line_info_get_direction(info)
  else
    Result := GPIOD_LINE_DIRECTION_AS_IS;
end;

function gpiod_line_info_get_edge_detection(info: pgpiod_line_info) : gpiod_line_edge;
begin
  if Assigned(_gpiod_line_info_get_edge_detection) then
    Result := _gpiod_line_info_get_edge_detection(info)
  else
    Result := GPIOD_LINE_EDGE_NONE;
end;

function gpiod_line_info_get_bias(info: pgpiod_line_info) : gpiod_line_bias;
begin
  if Assigned(_gpiod_line_info_get_bias) then
    Result := _gpiod_line_info_get_bias(info)
  else
    Result := GPIOD_LINE_BIAS_AS_IS;
end;

function gpiod_line_info_get_drive(info: pgpiod_line_info) : gpiod_line_drive;
begin
  if Assigned(_gpiod_line_info_get_drive) then
    Result := _gpiod_line_info_get_drive(info)
  else
    Result := GPIOD_LINE_DRIVE_PUSH_PULL;
end;

function gpiod_line_info_is_active_low(info: Pgpiod_line_info) : bool;
begin
  if Assigned(_gpiod_line_info_is_active_low) then
    Result := _gpiod_line_info_is_active_low(info)
  else
    Result := false;
end;

function gpiod_line_info_is_debounced(info: Pgpiod_line_info) : bool;
begin
  if Assigned(_gpiod_line_info_is_debounced) then
    Result := _gpiod_line_info_is_debounced(info)
  else
    Result := false;
end;

function gpiod_line_info_get_debounce_period_us(info: Pgpiod_line_info) : dword;
begin
  if Assigned(_gpiod_line_info_get_debounce_period_us) then
    Result := _gpiod_line_info_get_debounce_period_us(info)
  else
    Result := 0;
end;

function gpiod_line_info_get_event_clock(info: pgpiod_line_info) : gpiod_line_clock;
begin
  if Assigned(_gpiod_line_info_get_event_clock) then
    Result := _gpiod_line_info_get_event_clock(info)
  else
    Result := GPIOD_LINE_CLOCK_MONOTONIC;
end;

procedure gpiod_info_event_free(event: Pgpiod_info_event);
begin
  if Assigned(_gpiod_info_event_free) then
    _gpiod_info_event_free(event);
end;

function gpiod_info_event_get_event_type(event: pgpiod_info_event) : gpiod_info_event_type;
begin
  if Assigned(_gpiod_info_event_get_event_type) then
    Result := _gpiod_info_event_get_event_type(event)
  else
    Result := GPIOD_INFO_EVENT_LINE_REQUESTED;
end;

function gpiod_info_event_get_timestamp_ns(event: Pgpiod_info_event) : uint64_t;
begin
  if Assigned(_gpiod_info_event_get_timestamp_ns) then
    Result := _gpiod_info_event_get_timestamp_ns(event)
  else
    Result := 0;
end;

function gpiod_info_event_get_line_info(event: pgpiod_info_event) : pgpiod_line_info;
begin
  if Assigned(_gpiod_info_event_get_line_info) then
    Result := _gpiod_info_event_get_line_info(event)
  else
    Result := nil;
end;

function gpiod_line_settings_new() : pgpiod_line_settings;
begin
  if Assigned(_gpiod_line_settings_new) then
    Result := _gpiod_line_settings_new()
  else
    Result := nil;
end;

procedure gpiod_line_settings_free(settings: Pgpiod_line_settings);
begin
  if Assigned(_gpiod_line_settings_free) then
    _gpiod_line_settings_free(settings);
end;

procedure gpiod_line_settings_reset(settings: Pgpiod_line_settings);
begin
  if Assigned(_gpiod_line_settings_reset) then
    _gpiod_line_settings_reset(settings);
end;

function gpiod_line_settings_copy(settings: pgpiod_line_settings) : pgpiod_line_settings;
begin
  if Assigned(_gpiod_line_settings_copy) then
    Result := _gpiod_line_settings_copy(settings)
  else
    Result := nil;
end;

function gpiod_line_settings_set_direction(settings: Pgpiod_line_settings;
                                           direction: gpiod_line_direction) : longint;
begin
  if Assigned(_gpiod_line_settings_set_direction) then
    Result := _gpiod_line_settings_set_direction(settings, direction)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_settings_get_direction(settings: pgpiod_line_settings) : gpiod_line_direction;
begin
  if Assigned(_gpiod_line_settings_get_direction) then
    Result := _gpiod_line_settings_get_direction(settings)
  else
    Result := gpiod_line_direction(0);
end;

function gpiod_line_settings_set_edge_detection(settings: Pgpiod_line_settings;
                                                edge: gpiod_line_edge) : longint;
begin
  if Assigned(_gpiod_line_settings_set_edge_detection) then
    Result := _gpiod_line_settings_set_edge_detection(settings, edge)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_settings_get_edge_detection(settings: pgpiod_line_settings) : gpiod_line_edge;
begin
  if Assigned(_gpiod_line_settings_get_edge_detection) then
    Result := _gpiod_line_settings_get_edge_detection(settings)
  else
    Result := GPIOD_LINE_EDGE_NONE;
end;

function gpiod_line_settings_set_bias(settings: Pgpiod_line_settings;
                                      bias: gpiod_line_bias) : longint;
begin
  if Assigned(_gpiod_line_settings_set_bias) then
    Result := _gpiod_line_settings_set_bias(settings, bias)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_settings_get_bias(settings: pgpiod_line_settings) : gpiod_line_bias;
begin
  if Assigned(_gpiod_line_settings_get_bias) then
    Result := _gpiod_line_settings_get_bias(settings)
  else
    Result := GPIOD_LINE_BIAS_AS_IS;
end;

function gpiod_line_settings_set_drive(settings: Pgpiod_line_settings;
                                       drive: gpiod_line_drive) : longint;
begin
  if Assigned(_gpiod_line_settings_set_drive) then
    Result := _gpiod_line_settings_set_drive(settings, drive)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_settings_get_drive(settings: Pgpiod_line_settings) : gpiod_line_drive;
begin
  if Assigned(_gpiod_line_settings_get_drive) then
    Result := _gpiod_line_settings_get_drive(settings)
  else
    Result := GPIOD_LINE_DRIVE_PUSH_PULL;
end;

procedure gpiod_line_settings_set_active_low(settings: Pgpiod_line_settings;
                                             active_low: bool);
begin
  if Assigned(_gpiod_line_settings_set_active_low) then
    _gpiod_line_settings_set_active_low(settings, active_low);
end;

function gpiod_line_settings_get_active_low(settings: Pgpiod_line_settings) : bool;
begin
  if Assigned(_gpiod_line_settings_get_active_low) then
    Result := _gpiod_line_settings_get_active_low(settings)
  else
    Result := false;
end;

procedure gpiod_line_settings_set_debounce_period_us(settings: Pgpiod_line_settings;
                                                     period: dword);
begin
  if Assigned(_gpiod_line_settings_set_debounce_period_us) then
    _gpiod_line_settings_set_debounce_period_us(settings, period);
end;

function gpiod_line_settings_get_debounce_period_us(settings: Pgpiod_line_settings) : dword;
begin
  if Assigned(_gpiod_line_settings_get_debounce_period_us) then
    Result := _gpiod_line_settings_get_debounce_period_us(settings)
  else
    Result := 0;
end;

function gpiod_line_settings_set_event_clock(settings: Pgpiod_line_settings;
                                             event_clock: gpiod_line_clock) : longint;
begin
  if Assigned(_gpiod_line_settings_set_event_clock) then
    Result := _gpiod_line_settings_set_event_clock(settings, event_clock)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_settings_get_event_clock(settings: Pgpiod_line_settings) : gpiod_line_clock;
begin
  if Assigned(_gpiod_line_settings_get_event_clock) then
    Result := _gpiod_line_settings_get_event_clock(settings)
  else
    Result := GPIOD_LINE_CLOCK_MONOTONIC;
end;

function gpiod_line_settings_set_output_value(settings: Pgpiod_line_settings;
                                              value: gpiod_line_value) : longint;
begin
  if Assigned(_gpiod_line_settings_set_output_value) then
    Result := _gpiod_line_settings_set_output_value(settings, value)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_settings_get_output_value(settings: Pgpiod_line_settings) : gpiod_line_value;
begin
  if Assigned(_gpiod_line_settings_get_output_value) then
    Result := _gpiod_line_settings_get_output_value(settings)
  else
    Result := GPIOD_LINE_VALUE_ERROR;
end;

function gpiod_line_config_new() : pgpiod_line_config;
begin
  if Assigned(_gpiod_line_config_new) then
    Result := _gpiod_line_config_new()
  else
    Result := nil;
end;

procedure gpiod_line_config_free(config: Pgpiod_line_config);
begin
  if Assigned(_gpiod_line_config_free) then
    _gpiod_line_config_free(config);
end;

procedure gpiod_line_config_reset(config: Pgpiod_line_config);
begin
  if Assigned(_gpiod_line_config_reset) then
    _gpiod_line_config_reset(config);
end;

function gpiod_line_config_add_line_settings(config: Pgpiod_line_config;
                                             offsets: Pdword;
                                             num_offsets: csize_t;
                                             settings: Pgpiod_line_settings) : longint;
begin
  if Assigned(_gpiod_line_config_add_line_settings) then
    Result := _gpiod_line_config_add_line_settings(config, offsets, num_offsets, settings)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_config_get_line_settings(config: pgpiod_line_config;
                                             offset: cardinal) : pgpiod_line_settings;
begin
  if Assigned(_gpiod_line_config_get_line_settings) then
    Result := _gpiod_line_config_get_line_settings(config, offset)
  else
    Result := nil;
end;

function gpiod_line_config_set_output_values(config: Pgpiod_line_config;
                                             values: Pgpiod_line_value;
                                             num_values: csize_t) : longint;
begin
  if Assigned(_gpiod_line_config_set_output_values) then
    Result := _gpiod_line_config_set_output_values(config, values, num_values)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_config_get_num_configured_offsets(config: Pgpiod_line_config) : csize_t;
begin
  if Assigned(_gpiod_line_config_get_num_configured_offsets) then
    Result := _gpiod_line_config_get_num_configured_offsets(config)
  else
    Result := 0;
end;

function gpiod_line_config_get_configured_offsets(config: Pgpiod_line_config;
                                                  offsets: Pdword;
                                                  max_offsets: csize_t) : csize_t;
begin
  if Assigned(_gpiod_line_config_get_configured_offsets) then
    Result := _gpiod_line_config_get_configured_offsets(config, offsets, max_offsets)
  else
    Result := 0;
end;

function gpiod_request_config_new() : pgpiod_request_config;
begin
  if Assigned(_gpiod_request_config_new) then
    Result := _gpiod_request_config_new()
  else
    Result := nil;
end;

procedure gpiod_request_config_free(config: Pgpiod_request_config);
begin
  if Assigned(_gpiod_request_config_free) then
    _gpiod_request_config_free(config);
end;

procedure gpiod_request_config_set_consumer(config: Pgpiod_request_config;
                                            consumer: Pansichar);
begin
  if Assigned(_gpiod_request_config_set_consumer) then
    _gpiod_request_config_set_consumer(config, consumer);
end;

function gpiod_request_config_get_consumer(config: Pgpiod_request_config) : pansichar;
begin
  if Assigned(_gpiod_request_config_get_consumer) then
    Result := _gpiod_request_config_get_consumer(config)
  else
    Result := nil;
end;

procedure gpiod_request_config_set_event_buffer_size(config: Pgpiod_request_config;
                                                     event_buffer_size: csize_t);
begin
  if Assigned(_gpiod_request_config_set_event_buffer_size) then
    _gpiod_request_config_set_event_buffer_size(config, event_buffer_size);
end;

function gpiod_request_config_get_event_buffer_size(config: Pgpiod_request_config) : csize_t;
begin
  if Assigned(_gpiod_request_config_get_event_buffer_size) then
    Result := _gpiod_request_config_get_event_buffer_size(config)
  else
    Result := 0;
end;

procedure gpiod_line_request_release(request: Pgpiod_line_request);
begin
  if Assigned(_gpiod_line_request_release) then
    _gpiod_line_request_release(request);
end;

function gpiod_line_request_get_chip_name(request: Pgpiod_line_request) : pansichar;
begin
  if Assigned(_gpiod_line_request_get_chip_name) then
    Result := _gpiod_line_request_get_chip_name(request)
  else
    Result := nil;
end;

function gpiod_line_request_get_num_requested_lines(request: Pgpiod_line_request) : csize_t;
begin
  if Assigned(_gpiod_line_request_get_num_requested_lines) then
    Result := _gpiod_line_request_get_num_requested_lines(request)
  else
    Result := 0;
end;

function gpiod_line_request_get_requested_offsets(request: Pgpiod_line_request;
                                                  offsets: Pdword;
                                                  max_offsets: csize_t) : csize_t;
begin
  if Assigned(_gpiod_line_request_get_requested_offsets) then
    Result := _gpiod_line_request_get_requested_offsets(request, offsets, max_offsets)
  else
    Result := 0;
end;

function gpiod_line_request_get_value(request: pgpiod_line_request;
                                      offset: Cardinal) : gpiod_line_value;
begin
  if Assigned(_gpiod_line_request_get_value) then
    Result := _gpiod_line_request_get_value(request, offset)
  else
    Result := gpiod_line_value(0);
end;

function gpiod_line_request_get_values_subset(request: Pgpiod_line_request;
                                              num_values: csize_t;
                                              offsets: Pdword;
                                              values: Pgpiod_line_value) : longint;
begin
  if Assigned(_gpiod_line_request_get_values_subset) then
    Result := _gpiod_line_request_get_values_subset(request, num_values, offsets, values)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_request_get_values(request: Pgpiod_line_request;
                                       values: Pgpiod_line_value) : longint;
begin
  if Assigned(_gpiod_line_request_get_values) then
    Result := _gpiod_line_request_get_values(request, values)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_request_set_value(request: Pgpiod_line_request;
                                      offset: dword;
                                      value: gpiod_line_value) : longint;
begin
  if Assigned(_gpiod_line_request_set_value) then
    Result := _gpiod_line_request_set_value(request, offset, value)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_request_set_values_subset(request: Pgpiod_line_request;
                                              num_values: csize_t;
                                              offsets: Pdword;
                                              values: Pgpiod_line_value) : longint;
begin
  if Assigned(_gpiod_line_request_set_values_subset) then
    Result := _gpiod_line_request_set_values_subset(request, num_values, offsets, values)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_request_set_values(request: Pgpiod_line_request;
                                       values: Pgpiod_line_value) : longint;
begin
  if Assigned(_gpiod_line_request_set_values) then
    Result := _gpiod_line_request_set_values(request, values)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_request_reconfigure_lines(request: Pgpiod_line_request;
                                              config: Pgpiod_line_config) : longint;
begin
  if Assigned(_gpiod_line_request_reconfigure_lines) then
    Result := _gpiod_line_request_reconfigure_lines(request, config)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_request_get_fd(request: Pgpiod_line_request) : longint;
begin
  if Assigned(_gpiod_line_request_get_fd) then
    Result := _gpiod_line_request_get_fd(request)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_request_wait_edge_events(request: Pgpiod_line_request;
                                             timeout_ns: int64_t) : longint;
begin
  if Assigned(_gpiod_line_request_wait_edge_events) then
    Result := _gpiod_line_request_wait_edge_events(request, timeout_ns)
  else
    Result := GPIOR_FAIL;
end;

function gpiod_line_request_read_edge_events(request: Pgpiod_line_request;
                                             buffer: Pgpiod_edge_event_buffer;
                                             max_events: csize_t) : longint;
begin
  if Assigned(_gpiod_line_request_read_edge_events) then
    Result := _gpiod_line_request_read_edge_events(request, buffer, max_events)
  else
    Result := GPIOR_FAIL;
end;

procedure gpiod_edge_event_free(event: Pgpiod_edge_event);
begin
  if Assigned(_gpiod_edge_event_free) then
    _gpiod_edge_event_free(event)
end;

function gpiod_edge_event_copy(event: pgpiod_edge_event) : pgpiod_edge_event;
begin
  if Assigned(_gpiod_edge_event_copy) then
    Result := _gpiod_edge_event_copy(event)
  else
    Result := nil;
end;

function gpiod_edge_event_get_event_type(event: pgpiod_edge_event) : gpiod_edge_event_type;
begin
  if Assigned(_gpiod_edge_event_get_event_type) then
    Result := _gpiod_edge_event_get_event_type(event)
  else
    Result := GPIOD_EDGE_EVENT_RISING_EDGE;
end;

function gpiod_edge_event_get_timestamp_ns(event: Pgpiod_edge_event) : uint64_t;
begin
  if Assigned(_gpiod_edge_event_get_timestamp_ns) then
    Result := _gpiod_edge_event_get_timestamp_ns(event)
  else
    Result := 0;
end;

function gpiod_edge_event_get_line_offset(event: Pgpiod_edge_event) : dword;
begin
  if Assigned(_gpiod_edge_event_get_line_offset) then
    Result := _gpiod_edge_event_get_line_offset(event)
  else
    Result := 0;
end;

function gpiod_edge_event_get_global_seqno(event: Pgpiod_edge_event) : dword;
begin
  if Assigned(_gpiod_edge_event_get_global_seqno) then
    Result := _gpiod_edge_event_get_global_seqno(event)
  else
    Result := 0;
end;

function gpiod_edge_event_get_line_seqno(event: Pgpiod_edge_event) : dword;
begin
  if Assigned(_gpiod_edge_event_get_line_seqno) then
    Result := _gpiod_edge_event_get_line_seqno(event)
  else
    Result := 0;
end;

function gpiod_edge_event_buffer_new(capacity: csize_t) : pgpiod_edge_event_buffer;
begin
  if Assigned(_gpiod_edge_event_buffer_new) then
    Result := _gpiod_edge_event_buffer_new(capacity)
  else
    Result := nil;
end;

function gpiod_edge_event_buffer_get_capacity(buffer: Pgpiod_edge_event_buffer) : csize_t;
begin
  if Assigned(_gpiod_edge_event_buffer_get_capacity) then
    Result := _gpiod_edge_event_buffer_get_capacity(buffer)
  else
    Result := 0;
end;

procedure gpiod_edge_event_buffer_free(buffer: Pgpiod_edge_event_buffer);
begin
  if Assigned(_gpiod_edge_event_buffer_free) then
    _gpiod_edge_event_buffer_free(buffer);
end;

function gpiod_edge_event_buffer_get_event(buffer: pgpiod_edge_event_buffer;
                                           index: Cardinal) : pgpiod_edge_event;
begin
  if Assigned(_gpiod_edge_event_buffer_get_event) then
    Result := _gpiod_edge_event_buffer_get_event(buffer, index)
  else
    Result := nil;
end;

function gpiod_edge_event_buffer_get_num_events(buffer: Pgpiod_edge_event_buffer) : csize_t;
begin
  if Assigned(_gpiod_edge_event_buffer_get_num_events) then
    Result := _gpiod_edge_event_buffer_get_num_events(buffer)
  else
    Result := 0;
end;

function gpiod_is_gpiochip_device(path: Pansichar) : bool;
begin
  if Assigned(_gpiod_is_gpiochip_device) then
    Result := _gpiod_is_gpiochip_device(path)
  else
    Result := false;
end;

function gpiod_api_version(): Pansichar;
begin
  if Assigned(_gpiod_api_version) then
    Result := _gpiod_api_version()
  else
    Result := nil;
end;

end.
