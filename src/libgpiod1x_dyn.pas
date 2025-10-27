(******************************************************************************)
(*                            libGPIOD1x_dynlite                              *)
(*                   free pascal wrapper around GPIOD library                 *)
(*           https://git.kernel.org/pub/scm/libs/libgpiod/libgpiod.git/       *)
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
  GPIOD library v.1.x.x
  SPDX-License-Identifier: LGPL-2.1-or-later
  SPDX-FileCopyrightText: 2017-2018 Bartosz Golaszewski <bartekgola@gmail.com>
}

unit libgpiod1x_dyn;

{$mode objfpc}{$H+}

{$packrecords c}

interface

uses dynlibs, ctypes, SysUtils;

const
{$if defined(UNIX) and not defined(darwin)}
  gpiod1xDLL: Array [0..0] of string = ('libgpiod.so');
{$ELSE}
{$ifdef WINDOWS}
  gpiod1xDLL: Array [0..0] of string = ('gpiod.dll');
{$endif}
{$endif}

const
  GPIOD_LINE_BULK_MAX_LINES = 64; // Maximum number of GPIO lines that can be requested at once.

  GPIOD_OK                      = 0;
  GPIOD_ERROR                   = -1;

  GPIOD_LINE_REQUEST_DIRECTION_AS_IS      = 1; // Request the line(s), but don't change current direction.
  GPIOD_LINE_REQUEST_DIRECTION_INPUT      = 2; // Request the line(s) for reading the GPIO line state.
  GPIOD_LINE_REQUEST_DIRECTION_OUTPUT     = 3; // Request the line(s) for setting the GPIO line state.
  GPIOD_LINE_REQUEST_EVENT_FALLING_EDGE   = 4; // Only watch falling edge events.
  GPIOD_LINE_REQUEST_EVENT_RISING_EDGE    = 5; // Only watch rising edge events.
  GPIOD_LINE_REQUEST_EVENT_BOTH_EDGES     = 6; // Monitor both types of events.

  GPIOD_LINE_REQUEST_FLAG_OPEN_DRAIN      = $0001; // The line is an open-drain port.
  GPIOD_LINE_REQUEST_FLAG_OPEN_SOURCE     = $0002; // The line is an open-source port.
  GPIOD_LINE_REQUEST_FLAG_ACTIVE_LOW      = $0004; // The active state of the line is low (high is the default).
  GPIOD_LINE_REQUEST_FLAG_BIAS_DISABLE    = $0008; // The line has neither either pull-up nor pull-down resistor.
  GPIOD_LINE_REQUEST_FLAG_BIAS_PULL_DOWN  = $0010; // The line has pull-down resistor enabled.
  GPIOD_LINE_REQUEST_FLAG_BIAS_PULL_UP    = $0020; // The line has pull-up resistor enabled.

  GPIOD_LINE_EVENT_RISING_EDGE            = 1; // Rising edge event.
  GPIOD_LINE_EVENT_FALLING_EDGE           = 2; // Falling edge event.
  GPIOD_LINE_DIRECTION_INPUT              = 1; // Direction is input - we're reading the state of a GPIO line.
  GPIOD_LINE_DIRECTION_OUTPUT             = 2; // Direction is output - we're driving the GPIO line.
  GPIOD_LINE_ACTIVE_STATE_HIGH            = 1; // The active state of a GPIO is active-high.
  GPIOD_LINE_ACTIVE_STATE_LOW             = 2; // The active state of a GPIO is active-low.

  GPIOD_LINE_BIAS_AS_IS                   = 1; // The internal bias state is unknown.
  GPIOD_LINE_BIAS_DISABLE                 = 2; // The internal bias is disabled.
  GPIOD_LINE_BIAS_PULL_UP                 = 3; // The internal pull-up bias is enabled.
  GPIOD_LINE_BIAS_PULL_DOWN               = 4; // The internal pull-down bias is enabled.

  GPIOD_CTXLESS_FLAG_OPEN_DRAIN           = $0001; // The line is an open-drain port.
  GPIOD_CTXLESS_FLAG_OPEN_SOURCE          = $0002; // The line is an open-source port.
  GPIOD_CTXLESS_FLAG_BIAS_DISABLE         = $0004; // The line has neither either pull-up nor pull-down resistor
  GPIOD_CTXLESS_FLAG_BIAS_PULL_DOWN       = $0008; // The line has pull-down resistor enabled
  GPIOD_CTXLESS_FLAG_BIAS_PULL_UP         = $0010; // The line has pull-up resistor enabled

type
  timespec = record
      tv_sec : csize_t; // Seconds
      tv_nsec: clong; // Nanoseconds [0, 999'999'999]
  end;

  Ptimespec  = ^timespec;

  gpiod_line_event = record
    ts : timespec; { Best estimate of time of event occurrence. }
    event_type : cint; { Type of the event that occurred. }
  end;

  pgpiod_line_event = ^gpiod_line_event;

  pgpiod_chip = Pointer;
  pgpiod_line = Pointer;

  gpiod_line_bulk = record
    lines : Array [0..GPIOD_LINE_BULK_MAX_LINES-1] of pgpiod_line; { Buffer for line pointers. }
    num_lines : Cardinal; { Number of lines currently held in this structure. }
  end;

  pgpiod_line_bulk = ^gpiod_line_bulk;

  gpiod_line_request_config = record
      consumer : pansichar; { Name of the consumer. }
      request_type : cint; { Request type. }
      flags : cint; { Other configuration flags. }
  end;

  pgpiod_line_request_config = ^gpiod_line_request_config;

  pgpiod_ctxless_set_value_cb = procedure (data : Pointer); cdecl;


{
 * @brief Read current value from a single GPIO line.
 * @param device Name, path, number or label of the gpiochip.
 * @param offset Offset of the GPIO line.
 * @param active_low The active state of this line - true if low.
 * @param consumer Name of the consumer.
 * @return 0 or 1 (GPIO value) if the operation succeeds, -1 on error.}
function gpiod_ctxless_get_value(device: PAnsiChar;
                                 offset: Cardinal;
                                 active_low: cbool;
                                 consumer: PAnsiChar) : cint;
{
 * @brief Read current value from a single GPIO line.
 * @param device Name, path, number or label of the gpiochip.
 * @param offset Offset of the GPIO line.
 * @param active_low The active state of this line - true if low.
 * @param consumer Name of the consumer.
 * @param flags The flags for the line.
 * @return 0 or 1 (GPIO value) if the operation succeeds, -1 on error.}
function gpiod_ctxless_get_value_ext(device: PAnsichar;
                                     offset: Cardinal;
                                     active_low: cbool;
                                     consumer: PAnsiChar;
                                     flags: cint) : cint;
{
 * @brief Read current values from a set of GPIO lines.
 * @param device Name, path, number or label of the gpiochip.
 * @param offsets Array of offsets of lines whose values should be read.
 * @param values Buffer in which the values will be stored.
 * @param num_lines Number of lines, must be > 0.
 * @param active_low The active state of the lines - true if low.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on error.}
function gpiod_ctxless_get_value_multiple(device: PAnsiChar;
                                          offsets: PCardinal;
                                          values: Pcint;
                                          num_lines: Cardinal;
                                          active_low: cbool;
                                          consumer: PAnsiChar) : cint;
{
 * @brief Read current values from a set of GPIO lines.
 * @param device Name, path, number or label of the gpiochip.
 * @param offsets Array of offsets of lines whose values should be read.
 * @param values Buffer in which the values will be stored.
 * @param num_lines Number of lines, must be > 0.
 * @param active_low The active state of this line - true if low.
 * @param consumer Name of the consumer.
 * @param flags The flags for the lines.
 * @return 0 if the operation succeeds, -1 on error.}
function gpiod_ctxless_get_value_multiple_ext(device: PAnsiChar;
                                              offsets: PCardinal;
                                              values: Pcint;
                                              num_lines: Cardinal;
                                              active_low: cbool;
                                              consumer: PAnsiChar;
                                              flags: cint) : cint;
{
 * @brief Set value of a single GPIO line.
 * @param device Name, path, number or label of the gpiochip.
 * @param offset The offset of the GPIO line.
 * @param value New value (0 or 1).
 * @param active_low The active state of this line - true if low.
 * @param consumer Name of the consumer.
 * @param cb Optional callback function that will be called right after setting
 *           the value. Users can use this, for example, to pause the execution
 *           after toggling a GPIO.
 * @param data Optional user data that will be passed to the callback function.
 * @return 0 if the operation succeeds, -1 on error.}
function gpiod_ctxless_set_value(device: PAnsiChar;
                                 offset: Cardinal;
                                 value: cint;
                                 active_low: cbool;
                                 consumer: PAnsiChar;
                                 cb: pgpiod_ctxless_set_value_cb;
                                 data: Pointer) : cint;
{
 * @brief Set value of a single GPIO line.
 * @param device Name, path, number or label of the gpiochip.
 * @param offset The offset of the GPIO line.
 * @param value New value (0 or 1).
 * @param active_low The active state of this line - true if low.
 * @param consumer Name of the consumer.
 * @param cb Optional callback function that will be called right after setting
 *           the value. Users can use this, for example, to pause the execution
 *           after toggling a GPIO.
 * @param data Optional user data that will be passed to the callback function.
 * @param flags The flags for the line.
 * @return 0 if the operation succeeds, -1 on error.}
function gpiod_ctxless_set_value_ext(device: PAnsiChar;
                                     offset: Cardinal;
                                     value: cint;
                                     active_low: cbool;
                                     consumer: PAnsiChar;
                                     cb: pgpiod_ctxless_set_value_cb;
                                     data: Pointer;
                                     flags: cint) : cint;
{
 * @brief Set values of multiple GPIO lines.
 * @param device Name, path, number or label of the gpiochip.
 * @param offsets Array of offsets of lines the values of which should be set.
 * @param values Array of integers containing new values.
 * @param num_lines Number of lines, must be > 0.
 * @param active_low The active state of the lines - true if low.
 * @param consumer Name of the consumer.
 * @param cb Optional callback function that will be called right after setting
 *           all values. Works the same as in ::gpiod_ctxless_set_value.
 * @param data Optional user data that will be passed to the callback function.
 * @return 0 if the operation succeeds, -1 on error.}
function gpiod_ctxless_set_value_multiple(device: PAnsiChar;
                                          offsets: PCardinal;
                                          values: pcint;
                                          num_lines: Cardinal;
                                          active_low: cbool;
                                          consumer: PAnsiChar;
                                          cb: pgpiod_ctxless_set_value_cb;
                                          data: Pointer) : cint;
{
 * @brief Set values of multiple GPIO lines.
 * @param device Name, path, number or label of the gpiochip.
 * @param offsets Array of offsets of lines the values of which should be set.
 * @param values Array of integers containing new values.
 * @param num_lines Number of lines, must be > 0.
 * @param active_low The active state of this line - true if low.
 * @param consumer Name of the consumer.
 * @param cb Optional callback function that will be called right after setting
 *           all values. Works the same as in ::gpiod_ctxless_set_value.
 * @param data Optional user data that will be passed to the callback function.
 * @param flags The flags for the lines.
 * @return 0 if the operation succeeds, -1 on error.}
function gpiod_ctxless_set_value_multiple_ext(device: PAnsiChar;
                                              offsets: PCardinal;
                                              values: pcint;
                                              num_lines: Cardinal;
                                              active_low: cbool;
                                              consumer: PAnsiChar;
                                              cb: pgpiod_ctxless_set_value_cb;
                                              data: Pointer;
                                              flags: cint) : cint;
{
 * @brief Open a gpiochip by path.
 * @param path Path to the gpiochip device file.
 * @return GPIO chip handle or NULL if an error occurred.}
function gpiod_chip_open(path: PAnsiChar) : pgpiod_chip;
{
 * @brief Open a gpiochip by name.
 * @param name Name of the gpiochip to open.
 * @return GPIO chip handle or NULL if an error occurred.
 *
 * This routine appends name to '/dev/' to create the path.}
function gpiod_chip_open_by_name(name: pansichar) : pgpiod_chip;
{
 * @brief Open a gpiochip by number.
 * @param num Number of the gpiochip.
 * @return GPIO chip handle or NULL if an error occurred.
 *
 * This routine appends num to '/dev/gpiochip' to create the path.}
function gpiod_chip_open_by_number(num: Cardinal) : pgpiod_chip;
{
 * @brief Open a gpiochip by label.
 * @param label Label of the gpiochip to open.
 * @return GPIO chip handle or NULL if the chip with given label was not found
 *         or an error occured.
 * @note If the chip cannot be found but no other error occurred, errno is set
 *       to ENOENT.}
function gpiod_chip_open_by_label(alabel: PAnsiChar) : pgpiod_chip;
{
 * @brief Open a gpiochip based on the best guess what the path is.
 * @param descr String describing the gpiochip.
 * @return GPIO chip handle or NULL if an error occurred.
 *
 * This routine tries to figure out whether the user passed it the path to the
 * GPIO chip, its name, label or number as a string. Then it tries to open it
 * using one of the gpiod_chip_open
 *
 * variants.}
function gpiod_chip_open_lookup(descr: PAnsiChar) : pgpiod_chip;
{
 * @brief Close a GPIO chip handle and release all allocated resources.
 * @param chip The GPIO chip object.}
procedure gpiod_chip_close(chip: pgpiod_chip);
{
 * @brief Get the GPIO chip name as represented in the kernel.
 * @param chip The GPIO chip object.
 * @return Pointer to a human-readable string containing the chip name.}
function gpiod_chip_name(chip: pgpiod_chip) : PAnsiChar;
{
 * @brief Get the GPIO chip label as represented in the kernel.
 * @param chip The GPIO chip object.
 * @return Pointer to a human-readable string containing the chip label.}
function gpiod_chip_label(chip: pgpiod_chip) : PAnsiChar;
{
 * @brief Get the number of GPIO lines exposed by this chip.
 * @param chip The GPIO chip object.
 * @return Number of GPIO lines.}
function gpiod_chip_num_lines(chip: pgpiod_chip) : Cardinal;
{
 * @brief Get the handle to the GPIO line at given offset.
 * @param chip The GPIO chip object.
 * @param offset The offset of the GPIO line.
 * @return Pointer to the GPIO line handle or NULL if an error occured.}
function gpiod_chip_get_line(chip: pgpiod_chip;
                             offset: Cardinal) : pgpiod_line;
{
 * @brief Retrieve a set of lines and store them in a line bulk object.
 * @param chip The GPIO chip object.
 * @param offsets Array of offsets of lines to retrieve.
 * @param num_offsets Number of lines to retrieve.
 * @param bulk Line bulk object in which to store the line handles.
 * @return 0 on success, -1 on error.}
function gpiod_chip_get_lines(chip: pgpiod_chip;
                              offsets: PCardinal;
                              num_offsets: Cardinal;
                              bulk: pgpiod_line_bulk) : cint;
{
 * @brief Retrieve all lines exposed by a chip and store them in a bulk object.
 * @param chip The GPIO chip object.
 * @param bulk Line bulk object in which to store the line handles.
 * @return 0 on success, -1 on error.}
function gpiod_chip_get_all_lines(chip: pgpiod_chip;
                                  bulk: pgpiod_line_bulk) : cint;
{
 * @brief Find a GPIO line by name among lines associated with given GPIO chip.
 * @param chip The GPIO chip object.
 * @param name The name of the GPIO line.
 * @return Pointer to the GPIO line handle or NULL if the line could not be
 *         found or an error occurred.
 * @note In case a line with given name is not associated with given chip, the
 *       function sets errno to ENOENT.
 * @attention GPIO line names are not unique in the linux kernel, neither
 *            globally nor within a single chip. This function finds the first
 *            line with given name.}
function gpiod_chip_find_line(chip: pgpiod_chip;
                              name: PAnsiChar) : pgpiod_line;
{
 * @brief Find a set of GPIO lines by names among lines exposed by this chip.
 * @param chip The GPIO chip object.
 * @param names Array of pointers to C-strings containing the names of the
 *              lines to lookup. Must end with a NULL-pointer.
 * @param bulk Line bulk object in which the located lines will be stored.
 * @return 0 if all lines were located, -1 on error.
 * @note If at least one line from the list could not be found among the lines
 *       exposed by this chip, the function sets errno to ENOENT.
 * @attention GPIO line names are not unique in the linux kernel, neither
 *            globally nor within a single chip. This function finds the first
 *            line with given name.}
function gpiod_chip_find_lines(chip: pgpiod_chip;
                               names: PPAnsiChar;
                               bulk: pgpiod_line_bulk) : cint;
{
 * @brief Initialize a GPIO bulk object.
 * @param bulk Line bulk object.
 *
 * This routine simply sets the internally held number of lines to 0.}
procedure gpiod_line_bulk_init(bulk: pgpiod_line_bulk);
{
 * @brief Add a single line to a GPIO bulk object.
 * @param bulk Line bulk object.
 * @param line Line to add.}
procedure gpiod_line_bulk_add(bulk: pgpiod_line_bulk;
                              line: pgpiod_line);
{
 * @brief Retrieve the line handle from a line bulk object at given offset.
 * @param bulk Line bulk object.
 * @param offset Line offset.
 * @return Line handle at given offset.}
function gpiod_line_bulk_get_line(bulk: pgpiod_line_bulk;
                                  offset: Cardinal) : pgpiod_line;
{
 * @brief Retrieve the number of GPIO lines held by this line bulk object.
 * @param bulk Line bulk object.
 * @return Number of lines held by this line bulk.}
function gpiod_line_bulk_num_lines(bulk: pgpiod_line_bulk) : Cardinal;
{
 * @brief Read the GPIO line offset.
 * @param line GPIO line object.
 * @return Line offset.}
function gpiod_line_offset(line: pgpiod_line) : Cardinal;
{
 * @brief Read the GPIO line name.
 * @param line GPIO line object.
 * @return Name of the GPIO line as it is represented in the kernel. This
 *         routine returns a pointer to a null-terminated string or NULL if
 *         the line is unnamed.}
function gpiod_line_name(line: pgpiod_line) : PAnsiChar;
{
 * @brief Read the GPIO line consumer name.
 * @param line GPIO line object.
 * @return Name of the GPIO consumer name as it is represented in the
 *         kernel. This routine returns a pointer to a null-terminated string
 *         or NULL if the line is not used.}
function gpiod_line_consumer(line: pgpiod_line) : PAnsiChar;
{
 * @brief Read the GPIO line direction setting.
 * @param line GPIO line object.
 * @return Returns GPIOD_LINE_DIRECTION_INPUT or GPIOD_LINE_DIRECTION_OUTPUT.}
function gpiod_line_direction(line: pgpiod_line) : cint;
{
 * @brief Read the GPIO line active state setting.
 * @param line GPIO line object.
 * @return Returns GPIOD_LINE_ACTIVE_STATE_HIGH or GPIOD_LINE_ACTIVE_STATE_LOW.}
function gpiod_line_active_state(line: pgpiod_line) : cint;
{
 * @brief Read the GPIO line bias setting.
 * @param line GPIO line object.
 * @return Returns GPIOD_LINE_BIAS_PULL_UP, GPIOD_LINE_BIAS_PULL_DOWN,
 *         GPIOD_LINE_BIAS_DISABLE or GPIOD_LINE_BIAS_AS_IS.}
function gpiod_line_bias(line: pgpiod_line) : cint;
{
 * @brief Check if the line is currently in use.
 * @param line GPIO line object.
 * @return True if the line is in use, false otherwise.
 *
 * The user space can't know exactly why a line is busy. It may have been
 * requested by another process or hogged by the kernel. It only matters that
 * the line is used and we can't request it.}
function gpiod_line_is_used(line: pgpiod_line) : cbool;
{
 * @brief Check if the line is an open-drain GPIO.
 * @param line GPIO line object.
 * @return True if the line is an open-drain GPIO, false otherwise.}
function gpiod_line_is_open_drain(line: pgpiod_line) : cbool;
{
 * @brief Check if the line is an open-source GPIO.
 * @param line GPIO line object.
 * @return True if the line is an open-source GPIO, false otherwise.}
function gpiod_line_is_open_source(line: pgpiod_line) : cbool;
{
 * @brief Re-read the line info.
 * @param line GPIO line object.
 * @return 0 if the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * The line info is initially retrieved from the kernel by
 * gpiod_chip_get_line() and is later re-read after every successful request.
 * Users can use this function to manually re-read the line info when needed.
 *
 * We currently have no mechanism provided by the kernel for keeping the line
 * info synchronized and for the sake of speed and simplicity of this low-level
 * library we don't want to re-read the line info automatically everytime
 * a property is retrieved. Any daemon using this library must track the state
 * of lines on its own and call this routine if needed.
 *
 * The state of requested lines is kept synchronized (or rather cannot be
 * changed by external agents while the ownership of the line is taken) so
 * there's no need to call this function in that case.}
function gpiod_line_update(line: pgpiod_line) : cint;
{
 * @brief Reserve a single line.
 * @param line GPIO line object.
 * @param config Request options.
 * @param default_val Initial line value - only relevant if we're setting
 *                    the direction to output.
 * @return 0 if the line was properly reserved. In case of an error this
 *         routine returns -1 and sets the last error number.
 *
 * If this routine succeeds, the caller takes ownership of the GPIO line until
 * it's released.}
function gpiod_line_request(line: pgpiod_line;
                            config: pgpiod_line_request_config;
                            default_val: cint) : cint;
{
 * @brief Reserve a single line, set the direction to input.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @return 0 if the line was properly reserved, -1 on failure.}
function gpiod_line_request_input(line: pgpiod_line;
                                  consumer: PAnsiChar) : cint;
{
 * @brief Reserve a single line, set the direction to output.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param default_val Initial line value.
 * @return 0 if the line was properly reserved, -1 on failure.}
function gpiod_line_request_output(line: pgpiod_line;
                                   consumer: PAnsiChar;
                                   default_val: cint) : cint;
{
 * @brief Request rising edge event notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_rising_edge_events(line: pgpiod_line;
                                               consumer: PAnsiChar) : cint;
{
 * @brief Request falling edge event notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_falling_edge_events(line: pgpiod_line;
                                                consumer: PAnsiChar) : cint;
{
 * @brief Request both edge event notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_both_edges_events(line: pgpiod_line;
                                              consumer: PAnsiChar) : cint;
{
 * @brief Reserve a single line, set the direction to input.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the line was properly reserved, -1 on failure.}
function gpiod_line_request_input_flags(line: pgpiod_line;
                                        consumer: PAnsiChar;
                                        flags: cint) : cint;
{
 * @brief Reserve a single line, set the direction to output.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @param default_val Initial line value.
 * @return 0 if the line was properly reserved, -1 on failure.}
function gpiod_line_request_output_flags(line: pgpiod_line;
                                         consumer: PAnsiChar;
                                         flags: cint;
                                         default_val: cint) : cint;
{
 * @brief Request rising edge event notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_rising_edge_events_flags(line: pgpiod_line;
                                                     consumer: PAnsiChar;
                                                     flags: cint) : cint;
{
 * @brief Request falling edge event notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_falling_edge_events_flags(line: pgpiod_line;
                                                      consumer: PAnsiChar;
                                                      flags: cint) : cint;
{
 * @brief Request all event type notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_both_edges_events_flags(line: pgpiod_line;
                                                    consumer: PAnsiChar;
                                                    flags: cint) : cint;
{
 * @brief Reserve a set of GPIO lines.
 * @param bulk Set of GPIO lines to reserve.
 * @param config Request options.
 * @param default_vals Initial line values - only relevant if we're setting
 *                     the direction to output.
 * @return 0 if the all lines were properly requested. In case of an error
 *         this routine returns -1 and sets the last error number.
 *
 * If this routine succeeds, the caller takes ownership of the GPIO lines
 * until they're released. All the requested lines must be prodivided by the
 * same gpiochip.}
function gpiod_line_request_bulk(bulk: pgpiod_line_bulk;
                                 config: pgpiod_line_request_config;
                                 default_vals: pcint) : cint;
{
 * @brief Reserve a set of GPIO lines, set the direction to input.
 * @param bulk Set of GPIO lines to reserve.
 * @param consumer Name of the consumer.
 * @return 0 if the lines were properly reserved, -1 on failure.}
function gpiod_line_request_bulk_input(bulk: pgpiod_line_bulk;
                                       consumer: PAnsichar) : cint;
{
 * @brief Reserve a set of GPIO lines, set the direction to output.
 * @param bulk Set of GPIO lines to reserve.
 * @param consumer Name of the consumer.
 * @param default_vals Initial line values.
 * @return 0 if the lines were properly reserved, -1 on failure.}
function gpiod_line_request_bulk_output(bulk: pgpiod_line_bulk;
                                        consumer: PAnsichar;
                                        default_vals: pcint) : cint;
{
 * @brief Request rising edge event notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_bulk_rising_edge_events(bulk: pgpiod_line_bulk;
                                                    consumer: PAnsichar) : cint;
{
 * @brief Request falling edge event notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_bulk_falling_edge_events(bulk: pgpiod_line_bulk;
                                                     consumer: PAnsichar) : cint;
{
 * @brief Request all event type notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_bulk_both_edges_events(bulk: pgpiod_line_bulk;
                                                   consumer: PAnsichar) : cint;
{
 * @brief Reserve a set of GPIO lines, set the direction to input.
 * @param bulk Set of GPIO lines to reserve.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the lines were properly reserved, -1 on failure.}
function gpiod_line_request_bulk_input_flags(bulk: pgpiod_line_bulk;
                                             consumer: PAnsichar;
                                             flags: cint) : cint;
{
 * @brief Reserve a set of GPIO lines, set the direction to output.
 * @param bulk Set of GPIO lines to reserve.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @param default_vals Initial line values.
 * @return 0 if the lines were properly reserved, -1 on failure.}
function gpiod_line_request_bulk_output_flags(bulk: pgpiod_line_bulk;
                                              consumer: PAnsichar;
                                              flags: cint;
                                              default_vals: pcint) : cint;
{
 * @brief Request rising edge event notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_bulk_rising_edge_events_flags(bulk: pgpiod_line_bulk;
                                                          consumer: PAnsichar;
                                                          flags: cint) : cint;
{
 * @brief Request falling edge event notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_bulk_falling_edge_events_flags(bulk: pgpiod_line_bulk;
                                                           consumer: PAnsiChar;
                                                           flags: cint) : cint;
{
 * @brief Request all event type notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.}
function gpiod_line_request_bulk_both_edges_events_flags(bulk: pgpiod_line_bulk;
                                                         consumer: PAnsiChar;
                                                         flags: cint) : cint;
{
 * @brief Read current value of a single GPIO line.
 * @param line GPIO line object.
 * @return 0 or 1 if the operation succeeds. On error this routine returns -1
 *         and sets the last error number.}
function gpiod_line_get_value(line: pgpiod_line) : cint;
{
 * @brief Read current values of a set of GPIO lines.
 * @param bulk Set of GPIO lines to reserve.
 * @param values An array big enough to hold line_bulk->num_lines values.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * If succeeds, this routine fills the values array with a set of values in
 * the same order, the lines are added to line_bulk. If the lines were not
 * previously requested together, the behavior is undefined.}
function gpiod_line_get_value_bulk(bulk: pgpiod_line_bulk;
                                   values: Pcint) : cint;
{
 * @brief Set the value of a single GPIO line.
 * @param line GPIO line object.
 * @param value New value.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.}
function gpiod_line_set_value(line: pgpiod_line;
                              value: cint) : cint;
{
 * @brief Set the values of a set of GPIO lines.
 * @param bulk Set of GPIO lines to reserve.
 * @param values An array holding line_bulk->num_lines new values for lines.
 *               A NULL pointer is interpreted as a logical low for all lines.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * If the lines were not previously requested together, the behavior is
 * undefined.}
function gpiod_line_set_value_bulk(bulk: pgpiod_line_bulk;
                                   values: Pcint) : cint;
{
 * @brief Update the configuration of a single GPIO line.
 * @param line GPIO line object.
 * @param direction Updated direction which may be one of
 *                  GPIOD_LINE_REQUEST_DIRECTION_AS_IS,
 *                  GPIOD_LINE_REQUEST_DIRECTION_INPUT, or
 *                  GPIOD_LINE_REQUEST_DIRECTION_OUTPUT.
 * @param flags Replacement flags.
 * @param value The new output value for the line when direction is
 *              GPIOD_LINE_REQUEST_DIRECTION_OUTPUT.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.}
function gpiod_line_set_config(line: pgpiod_line;
                               direction: cint;
                               flags: cint;
                               value: cint) : cint;
{
 * @brief Update the configuration of a set of GPIO lines.
 * @param bulk Set of GPIO lines.
 * @param direction Updated direction which may be one of
 *                  GPIOD_LINE_REQUEST_DIRECTION_AS_IS,
 *                  GPIOD_LINE_REQUEST_DIRECTION_INPUT, or
 *                  GPIOD_LINE_REQUEST_DIRECTION_OUTPUT.
 * @param flags Replacement flags.
 * @param values An array holding line_bulk->num_lines new logical values
 *               for lines when direction is
 *               GPIOD_LINE_REQUEST_DIRECTION_OUTPUT.
 *               A NULL pointer is interpreted as a logical low for all lines.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * If the lines were not previously requested together, the behavior is
 * undefined.}
function gpiod_line_set_config_bulk(bulk: pgpiod_line_bulk;
                                    direction: cint;
                                    flags: cint;
                                    values: Pcint) : cint;
{
 * @brief Update the configuration flags of a single GPIO line.
 * @param line GPIO line object.
 * @param flags Replacement flags.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.}
function gpiod_line_set_flags(line: pgpiod_line;
                              flags: cint) : cint;
{
 * @brief Update the configuration flags of a set of GPIO lines.
 * @param bulk Set of GPIO lines.
 * @param flags Replacement flags.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * If the lines were not previously requested together, the behavior is
 * undefined.}
function gpiod_line_set_flags_bulk(bulk: pgpiod_line_bulk;
                                   flags: cint) : cint;
{
 * @brief Set the direction of a single GPIO line to input.
 * @param line GPIO line object.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.}
function gpiod_line_set_direction_input(line: pgpiod_line) : cint;
{
 * @brief Set the direction of a set of GPIO lines to input.
 * @param bulk Set of GPIO lines.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * If the lines were not previously requested together, the behavior is
 * undefined.}
function gpiod_line_set_direction_input_bulk(bulk: pgpiod_line_bulk) : cint;
{
 * @brief Set the direction of a single GPIO line to output.
 * @param line GPIO line object.
 * @param value The logical value output on the line.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.}
function gpiod_line_set_direction_output(line: pgpiod_line;
                                         value: cint) : cint;
{
 * @brief Set the direction of a set of GPIO lines to output.
 * @param bulk Set of GPIO lines.
 * @param values An array holding line_bulk->num_lines new logical values
 *               for lines.  A NULL pointer is interpreted as a logical low
 *               for all lines.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * If the lines were not previously requested together, the behavior is
 * undefined.}
function gpiod_line_set_direction_output_bulk(bulk: pgpiod_line_bulk;
                                              values: Pcint) : cint;
{
 * @brief Wait for an event on a single line.
 * @param line GPIO line object.
 * @param timeout Wait time limit.
 * @return 0 if wait timed out, -1 if an error occurred, 1 if an event
 *         occurred.}
function gpiod_line_event_wait(line: pgpiod_line;
                               timeout: Ptimespec) : cint;
{
 * @brief Wait for events on a set of lines.
 * @param bulk Set of GPIO lines to monitor.
 * @param timeout Wait time limit.
 * @param event_bulk Bulk object in which to store the line handles on which
 *                   events occurred. Can be NULL.
 * @return 0 if wait timed out, -1 if an error occurred, 1 if at least one
 *         event occurred.}
function gpiod_line_event_wait_bulk(line: pgpiod_line_bulk;
                                    timeout: Ptimespec;
                                    event_bulk: pgpiod_line_bulk) : cint;
{
 * @brief Read next pending event from the GPIO line.
 * @param line GPIO line object.
 * @param event Buffer to which the event data will be copied.
 * @return 0 if the event was read correctly, -1 on error.
 * @note This function will block if no event was queued for this line.}
function gpiod_line_event_read(line: pgpiod_line;
                               event: pgpiod_line_event) : cint;
{
 * @brief Read up to a certain number of events from the GPIO line.
 * @param line GPIO line object.
 * @param events Buffer to which the event data will be copied. Must hold at
 *               least the amount of events specified in num_events.
 * @param num_events Specifies how many events can be stored in the buffer.
 * @return On success returns the number of events stored in the buffer, on
 *         failure -1 is returned.}
function gpiod_line_event_read_multiple(line: pgpiod_line;
                                        events: pgpiod_line_event;
                                        num_events: Cardinal) : cint;
{
 * @brief Release a previously reserved line.
 * @param line GPIO line object.}
procedure gpiod_line_release(line: pgpiod_line);
{
 * @brief Release a set of previously reserved lines.
 * @param bulk Set of GPIO lines to release.
 *
 * If the lines were not previously requested together, the behavior is
 * undefined.}
procedure gpiod_line_release_bulk(bulk: pgpiod_line_bulk);
{
 * @brief Check if the calling user has ownership of this line.
 * @param line GPIO line object.
 * @return True if given line was requested, false otherwise.}
function gpiod_line_is_requested(line: pgpiod_line) : cbool;
{
 * @brief Check if the calling user has neither requested ownership of this
 *        line nor configured any event notifications.
 * @param line GPIO line object.
 * @return True if given line is free, false otherwise.}
function gpiod_line_is_free(line: pgpiod_line) : cbool;
{
 * @brief Get the API version of the library as a human-readable string.
 * @return Human-readable string containing the library version.}
function gpiod_version_string() : PAnsiChar;

function Isgpiod1xloaded: boolean; 
function Initgpiod1xInterface(const aLibs : Array of String): boolean; overload; 
function Destroygpiod1xInterface: boolean; 

implementation

var
  gpiod1xloaded: boolean = False;
  gpiod1xLib: Array of HModule;
resourcestring
  SFailedToLoadgpiod1x = 'Failed to load gpiod1x library';

type

  p_gpiod_ctxless_get_value = function(device: PAnsiChar;
                                       offset: Cardinal;
                                       active_low: cbool;
                                       consumer: PAnsiChar) : cint; cdecl;
  p_gpiod_ctxless_get_value_ext = function(device: PAnsichar;
                                           offset: Cardinal;
                                           active_low: cbool;
                                           consumer: PAnsiChar;
                                           flags: cint) : cint; cdecl;
  p_gpiod_ctxless_get_value_multiple = function(device: PAnsiChar;
                                                offsets: PCardinal;
                                                values: Pcint;
                                                num_lines: Cardinal;
                                                active_low: cbool;
                                                consumer: PAnsiChar) : cint; cdecl;
  p_gpiod_ctxless_get_value_multiple_ext = function(device: PAnsiChar;
                                                    offsets: PCardinal;
                                                    values: Pcint;
                                                    num_lines: Cardinal;
                                                    active_low: cbool;
                                                    consumer: PAnsiChar;
                                                    flags: cint) : cint; cdecl;
  p_gpiod_ctxless_set_value = function(device: PAnsiChar;
                                       offset: Cardinal;
                                       value: cint;
                                       active_low: cbool;
                                       consumer: PAnsiChar;
                                       cb: pgpiod_ctxless_set_value_cb;
                                       data: Pointer) : cint; cdecl;
  p_gpiod_ctxless_set_value_ext = function(device: PAnsiChar;
                                           offset: Cardinal;
                                           value: cint;
                                           active_low: cbool;
                                           consumer: PAnsiChar;
                                           cb: pgpiod_ctxless_set_value_cb;
                                           data: Pointer;
                                           flags: cint) : cint; cdecl;
  p_gpiod_ctxless_set_value_multiple = function(device: PAnsiChar;
                                                offsets: PCardinal;
                                                values: pcint;
                                                num_lines: Cardinal;
                                                active_low: cbool;
                                                consumer: PAnsiChar;
                                                cb: pgpiod_ctxless_set_value_cb;
                                                data: Pointer) : cint; cdecl;
  p_gpiod_ctxless_set_value_multiple_ext = function(device: PAnsiChar;
                                                    offsets: PCardinal;
                                                    values: pcint;
                                                    num_lines: Cardinal;
                                                    active_low: cbool;
                                                    consumer: PAnsiChar;
                                                    cb: pgpiod_ctxless_set_value_cb;
                                                    data: Pointer;
                                                    flags: cint) : cint; cdecl;
  p_gpiod_chip_open = function(path: PAnsiChar) : pgpiod_chip; cdecl;
  p_gpiod_chip_open_by_name = function(name: pansichar) : pgpiod_chip; cdecl;
  p_gpiod_chip_open_by_number = function(num: Cardinal) : pgpiod_chip; cdecl;
  p_gpiod_chip_open_by_label = function(alabel: PAnsiChar) : pgpiod_chip; cdecl;
  p_gpiod_chip_open_lookup = function(descr: PAnsiChar) : pgpiod_chip; cdecl;
  p_gpiod_chip_close = procedure(chip: pgpiod_chip); cdecl;
  p_gpiod_chip_name = function(chip: pgpiod_chip) : PAnsiChar; cdecl;
  p_gpiod_chip_label = function(chip: pgpiod_chip) : PAnsiChar; cdecl;
  p_gpiod_chip_num_lines = function(chip: pgpiod_chip) : Cardinal; cdecl;
  p_gpiod_chip_get_line = function(chip: pgpiod_chip;
                                   offset: Cardinal) : pgpiod_line; cdecl;
  p_gpiod_chip_get_lines = function(chip: pgpiod_chip;
                                    offsets: PCardinal;
                                    num_offsets: Cardinal;
                                    bulk: pgpiod_line_bulk) : cint; cdecl;
  p_gpiod_chip_get_all_lines = function(chip: pgpiod_chip;
                                        bulk: pgpiod_line_bulk) : cint; cdecl;
  p_gpiod_chip_find_line = function(chip: pgpiod_chip;
                                    name: PAnsiChar) : pgpiod_line; cdecl;
  p_gpiod_chip_find_lines = function(chip: pgpiod_chip;
                                     names: PPAnsiChar;
                                     bulk: pgpiod_line_bulk) : cint; cdecl;
  p_gpiod_line_bulk_init = procedure(bulk: pgpiod_line_bulk); cdecl;
  p_gpiod_line_bulk_add = procedure(bulk: pgpiod_line_bulk;
                                    line: pgpiod_line); cdecl;
  p_gpiod_line_bulk_get_line = function(bulk: pgpiod_line_bulk;
                                        offset: Cardinal) : pgpiod_line; cdecl;
  p_gpiod_line_bulk_num_lines = function(bulk: pgpiod_line_bulk) : Cardinal; cdecl;
  p_gpiod_line_offset = function(line: pgpiod_line) : Cardinal; cdecl;
  p_gpiod_line_name = function(line: pgpiod_line) : PAnsiChar; cdecl;
  p_gpiod_line_consumer = function(line: pgpiod_line) : PAnsiChar; cdecl;
  p_gpiod_line_direction = function(line: pgpiod_line) : cint; cdecl;
  p_gpiod_line_active_state = function(line: pgpiod_line) : cint; cdecl;
  p_gpiod_line_bias = function(line: pgpiod_line) : cint; cdecl;
  p_gpiod_line_is_used = function(line: pgpiod_line) : cbool; cdecl;
  p_gpiod_line_is_open_drain = function(line: pgpiod_line) : cbool; cdecl;
  p_gpiod_line_is_open_source = function(line: pgpiod_line) : cbool; cdecl;
  p_gpiod_line_update = function(line: pgpiod_line) : cint; cdecl;
  p_gpiod_line_request = function(line: pgpiod_line;
                                  config: pgpiod_line_request_config;
                                  default_val: cint) : cint; cdecl;
  p_gpiod_line_request_input = function(line: pgpiod_line;
                                        consumer: PAnsiChar) : cint; cdecl;
  p_gpiod_line_request_output = function(line: pgpiod_line;
                                         consumer: PAnsiChar;
                                         default_val: cint) : cint; cdecl;
  p_gpiod_line_request_rising_edge_events = function(line: pgpiod_line;
                                                     consumer: PAnsiChar) : cint; cdecl;
  p_gpiod_line_request_falling_edge_events = function(line: pgpiod_line;
                                                      consumer: PAnsiChar) : cint; cdecl;
  p_gpiod_line_request_both_edges_events = function(line: pgpiod_line;
                                                    consumer: PAnsiChar) : cint; cdecl;
  p_gpiod_line_request_input_flags = function(line: pgpiod_line;
                                              consumer: PAnsiChar;
                                              flags: cint) : cint; cdecl;
  p_gpiod_line_request_output_flags = function(line: pgpiod_line;
                                               consumer: PAnsiChar;
                                               flags: cint;
                                               default_val: cint) : cint; cdecl;
  p_gpiod_line_request_rising_edge_events_flags = function(line: pgpiod_line;
                                                           consumer: PAnsiChar;
                                                           flags: cint) : cint; cdecl;
  p_gpiod_line_request_falling_edge_events_flags = function(line: pgpiod_line;
                                                            consumer: PAnsiChar;
                                                            flags: cint) : cint; cdecl;
  p_gpiod_line_request_both_edges_events_flags = function(line: pgpiod_line;
                                                          consumer: PAnsiChar;
                                                          flags: cint) : cint; cdecl;
  p_gpiod_line_request_bulk = function(bulk: pgpiod_line_bulk;
                                       config: pgpiod_line_request_config;
                                       default_vals: pcint) : cint; cdecl;
  p_gpiod_line_request_bulk_input = function(bulk: pgpiod_line_bulk;
                                             consumer: PAnsichar) : cint; cdecl;
  p_gpiod_line_request_bulk_output = function(bulk: pgpiod_line_bulk;
                                              consumer: PAnsichar;
                                              default_vals: pcint) : cint; cdecl;
  p_gpiod_line_request_bulk_rising_edge_events = function(bulk: pgpiod_line_bulk;
                                                          consumer: PAnsichar) : cint; cdecl;
  p_gpiod_line_request_bulk_falling_edge_events = function(bulk: pgpiod_line_bulk;
                                                           consumer: PAnsichar) : cint; cdecl;
  p_gpiod_line_request_bulk_both_edges_events = function(bulk: pgpiod_line_bulk;
                                                         consumer: PAnsichar) : cint; cdecl;
  p_gpiod_line_request_bulk_input_flags = function(bulk: pgpiod_line_bulk;
                                                   consumer: PAnsichar;
                                                   flags: cint) : cint; cdecl;
  p_gpiod_line_request_bulk_output_flags = function(bulk: pgpiod_line_bulk;
                                                    consumer: PAnsichar;
                                                    flags: cint;
                                                    default_vals: pcint) : cint; cdecl;
  p_gpiod_line_request_bulk_rising_edge_events_flags = function(bulk: pgpiod_line_bulk;
                                                                consumer: PAnsichar;
                                                                flags: cint) : cint; cdecl;
  p_gpiod_line_request_bulk_falling_edge_events_flags = function(bulk: pgpiod_line_bulk;
                                                                 consumer: PAnsiChar;
                                                                 flags: cint) : cint; cdecl;
  p_gpiod_line_request_bulk_both_edges_events_flags = function(bulk: pgpiod_line_bulk;
                                                               consumer: PAnsiChar;
                                                               flags: cint) : cint; cdecl;
  p_gpiod_line_get_value = function(line: pgpiod_line) : cint; cdecl;
  p_gpiod_line_get_value_bulk = function(bulk: pgpiod_line_bulk;
                                         values: Pcint) : cint; cdecl;
  p_gpiod_line_set_value = function(line: pgpiod_line;
                                    value: cint) : cint; cdecl;
  p_gpiod_line_set_value_bulk = function(bulk: pgpiod_line_bulk;
                                         values: Pcint) : cint; cdecl;
  p_gpiod_line_set_config = function(line: pgpiod_line;
                                     direction: cint;
                                     flags: cint;
                                     value: cint) : cint; cdecl;
  p_gpiod_line_set_config_bulk = function(bulk: pgpiod_line_bulk;
                                          direction: cint;
                                          flags: cint;
                                          values: Pcint) : cint; cdecl;
  p_gpiod_line_set_flags = function(line: pgpiod_line;
                                    flags: cint) : cint; cdecl;
  p_gpiod_line_set_flags_bulk = function(bulk: pgpiod_line_bulk;
                                         flags: cint) : cint; cdecl;
  p_gpiod_line_set_direction_input = function(line: pgpiod_line) : cint; cdecl;
  p_gpiod_line_set_direction_input_bulk = function(bulk: pgpiod_line_bulk) : cint; cdecl;
  p_gpiod_line_set_direction_output = function(line: pgpiod_line;
                                               value: cint) : cint; cdecl;
  p_gpiod_line_set_direction_output_bulk = function(bulk: pgpiod_line_bulk;
                                                    values: Pcint) : cint; cdecl;
  p_gpiod_line_event_wait = function(line: pgpiod_line;
                                     timeout: Ptimespec) : cint; cdecl;
  p_gpiod_line_event_wait_bulk = function(line: pgpiod_line_bulk;
                                          timeout: Ptimespec;
                                          event_bulk: pgpiod_line_bulk) : cint; cdecl;
  p_gpiod_line_event_read = function(line: pgpiod_line;
                                     event: pgpiod_line_event) : cint; cdecl;
  p_gpiod_line_event_read_multiple = function(line: pgpiod_line;
                                              events: pgpiod_line_event;
                                              num_events: Cardinal) : cint; cdecl;
  p_gpiod_line_release = procedure(line: pgpiod_line); cdecl;
  p_gpiod_line_release_bulk = procedure(bulk: pgpiod_line_bulk); cdecl;
  p_gpiod_line_is_requested = function(line: pgpiod_line) : cbool; cdecl;
  p_gpiod_line_is_free = function(line: pgpiod_line) : cbool; cdecl;
  p_gpiod_version_string = function() : PAnsiChar; cdecl;

var

  _gpiod_ctxless_get_value : p_gpiod_ctxless_get_value = nil;
  _gpiod_ctxless_get_value_ext : p_gpiod_ctxless_get_value_ext = nil;
  _gpiod_ctxless_get_value_multiple : p_gpiod_ctxless_get_value_multiple = nil;
  _gpiod_ctxless_get_value_multiple_ext : p_gpiod_ctxless_get_value_multiple_ext = nil;
  _gpiod_ctxless_set_value : p_gpiod_ctxless_set_value = nil;
  _gpiod_ctxless_set_value_ext : p_gpiod_ctxless_set_value_ext = nil;
  _gpiod_ctxless_set_value_multiple : p_gpiod_ctxless_set_value_multiple = nil;
  _gpiod_ctxless_set_value_multiple_ext : p_gpiod_ctxless_set_value_multiple_ext = nil;
  _gpiod_chip_open : p_gpiod_chip_open = nil;
  _gpiod_chip_open_by_name : p_gpiod_chip_open_by_name = nil;
  _gpiod_chip_open_by_number : p_gpiod_chip_open_by_number = nil;
  _gpiod_chip_open_by_label : p_gpiod_chip_open_by_label = nil;
  _gpiod_chip_open_lookup : p_gpiod_chip_open_lookup = nil;
  _gpiod_chip_close : p_gpiod_chip_close = nil;
  _gpiod_chip_name : p_gpiod_chip_name = nil;
  _gpiod_chip_label : p_gpiod_chip_label = nil;
  _gpiod_chip_num_lines : p_gpiod_chip_num_lines = nil;
  _gpiod_chip_get_line : p_gpiod_chip_get_line = nil;
  _gpiod_chip_get_lines : p_gpiod_chip_get_lines = nil;
  _gpiod_chip_get_all_lines : p_gpiod_chip_get_all_lines = nil;
  _gpiod_chip_find_line : p_gpiod_chip_find_line = nil;
  _gpiod_chip_find_lines : p_gpiod_chip_find_lines = nil;
  _gpiod_line_bulk_init : p_gpiod_line_bulk_init = nil;
  _gpiod_line_bulk_add : p_gpiod_line_bulk_add = nil;
  _gpiod_line_bulk_get_line : p_gpiod_line_bulk_get_line = nil;
  _gpiod_line_bulk_num_lines : p_gpiod_line_bulk_num_lines = nil;
  _gpiod_line_offset : p_gpiod_line_offset = nil;
  _gpiod_line_name : p_gpiod_line_name = nil;
  _gpiod_line_consumer : p_gpiod_line_consumer = nil;
  _gpiod_line_direction : p_gpiod_line_direction = nil;
  _gpiod_line_active_state : p_gpiod_line_active_state = nil;
  _gpiod_line_bias : p_gpiod_line_bias = nil;
  _gpiod_line_is_used : p_gpiod_line_is_used = nil;
  _gpiod_line_is_open_drain : p_gpiod_line_is_open_drain = nil;
  _gpiod_line_is_open_source : p_gpiod_line_is_open_source = nil;
  _gpiod_line_update : p_gpiod_line_update = nil;
  _gpiod_line_request : p_gpiod_line_request = nil;
  _gpiod_line_request_input : p_gpiod_line_request_input = nil;
  _gpiod_line_request_output : p_gpiod_line_request_output = nil;
  _gpiod_line_request_rising_edge_events : p_gpiod_line_request_rising_edge_events = nil;
  _gpiod_line_request_falling_edge_events : p_gpiod_line_request_falling_edge_events = nil;
  _gpiod_line_request_both_edges_events : p_gpiod_line_request_both_edges_events = nil;
  _gpiod_line_request_input_flags : p_gpiod_line_request_input_flags = nil;
  _gpiod_line_request_output_flags : p_gpiod_line_request_output_flags = nil;
  _gpiod_line_request_rising_edge_events_flags : p_gpiod_line_request_rising_edge_events_flags = nil;
  _gpiod_line_request_falling_edge_events_flags : p_gpiod_line_request_falling_edge_events_flags = nil;
  _gpiod_line_request_both_edges_events_flags : p_gpiod_line_request_both_edges_events_flags = nil;
  _gpiod_line_request_bulk : p_gpiod_line_request_bulk = nil;
  _gpiod_line_request_bulk_input : p_gpiod_line_request_bulk_input = nil;
  _gpiod_line_request_bulk_output : p_gpiod_line_request_bulk_output = nil;
  _gpiod_line_request_bulk_rising_edge_events : p_gpiod_line_request_bulk_rising_edge_events = nil;
  _gpiod_line_request_bulk_falling_edge_events : p_gpiod_line_request_bulk_falling_edge_events = nil;
  _gpiod_line_request_bulk_both_edges_events : p_gpiod_line_request_bulk_both_edges_events = nil;
  _gpiod_line_request_bulk_input_flags : p_gpiod_line_request_bulk_input_flags = nil;
  _gpiod_line_request_bulk_output_flags : p_gpiod_line_request_bulk_output_flags = nil;
  _gpiod_line_request_bulk_rising_edge_events_flags : p_gpiod_line_request_bulk_rising_edge_events_flags = nil;
  _gpiod_line_request_bulk_falling_edge_events_flags : p_gpiod_line_request_bulk_falling_edge_events_flags = nil;
  _gpiod_line_request_bulk_both_edges_events_flags : p_gpiod_line_request_bulk_both_edges_events_flags = nil;
  _gpiod_line_get_value : p_gpiod_line_get_value = nil;
  _gpiod_line_get_value_bulk : p_gpiod_line_get_value_bulk = nil;
  _gpiod_line_set_value : p_gpiod_line_set_value = nil;
  _gpiod_line_set_value_bulk : p_gpiod_line_set_value_bulk = nil;
  _gpiod_line_set_config : p_gpiod_line_set_config = nil;
  _gpiod_line_set_config_bulk : p_gpiod_line_set_config_bulk = nil;
  _gpiod_line_set_flags : p_gpiod_line_set_flags = nil;
  _gpiod_line_set_flags_bulk : p_gpiod_line_set_flags_bulk = nil;
  _gpiod_line_set_direction_input : p_gpiod_line_set_direction_input = nil;
  _gpiod_line_set_direction_input_bulk : p_gpiod_line_set_direction_input_bulk = nil;
  _gpiod_line_set_direction_output : p_gpiod_line_set_direction_output = nil;
  _gpiod_line_set_direction_output_bulk : p_gpiod_line_set_direction_output_bulk = nil;
  _gpiod_line_event_wait : p_gpiod_line_event_wait = nil;
  _gpiod_line_event_wait_bulk : p_gpiod_line_event_wait_bulk = nil;
  _gpiod_line_event_read : p_gpiod_line_event_read = nil;
  _gpiod_line_event_read_multiple : p_gpiod_line_event_read_multiple = nil;
  _gpiod_line_release : p_gpiod_line_release = nil;
  _gpiod_line_release_bulk : p_gpiod_line_release_bulk = nil;
  _gpiod_line_is_requested : p_gpiod_line_is_requested = nil;
  _gpiod_line_is_free : p_gpiod_line_is_free = nil;
  _gpiod_version_string : p_gpiod_version_string = nil;

{$IFNDEF WINDOWS}
{ Try to load all library versions until you find or run out }
procedure LoadLibUnix(const aLibs : Array of String);
var i : integer;
begin
  for i := 0 to High(aLibs) do
  begin
    gpiod1xLib[i] := LoadLibrary(aLibs[i]);
  end;
end;

{$ELSE WINDOWS}
procedure LoadLibsWin(const aLibs : Array of String);
var i : integer;
begin
  for i := 0 to High(aLibs) do
  begin
    gpiod1xLib[i] := LoadLibrary(aLibs[i]);
  end;
end;

{$ENDIF WINDOWS}

function Isgpiod1xloaded: boolean;
begin
  Result := gpiod1xloaded;
end;

procedure UnloadLibraries;
var i : integer;
begin
  gpiod1xloaded := False;
  for i := 0 to High(gpiod1xLib) do
  if gpiod1xLib[i] <> NilHandle then
  begin
    FreeLibrary(gpiod1xLib[i]);
    gpiod1xLib[i] := NilHandle;
  end;
end;

function LoadLibraries(const aLibs : Array of String): boolean;
var i : integer;
begin
  SetLength(gpiod1xLib, Length(aLibs));
  Result := False;
  {$IFDEF WINDOWS}
  LoadLibsWin(aLibs);
  {$ELSE}
  LoadLibUnix(aLibs);
  {$ENDIF}
  for i := 0 to High(aLibs) do
  if gpiod1xLib[i] <> NilHandle then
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

procedure Loadgpiod1xEntryPoints;
begin
  _gpiod_ctxless_get_value := p_gpiod_ctxless_get_value(GetProcAddr(gpiod1xLib, 'gpiod_ctxless_get_value'));
  _gpiod_ctxless_get_value_ext := p_gpiod_ctxless_get_value_ext(GetProcAddr(gpiod1xLib, 'gpiod_ctxless_get_value_ext'));
  _gpiod_ctxless_get_value_multiple := p_gpiod_ctxless_get_value_multiple(GetProcAddr(gpiod1xLib, 'gpiod_ctxless_get_value_multiple'));
  _gpiod_ctxless_get_value_multiple_ext := p_gpiod_ctxless_get_value_multiple_ext(GetProcAddr(gpiod1xLib, 'gpiod_ctxless_get_value_multiple_ext'));
  _gpiod_ctxless_set_value := p_gpiod_ctxless_set_value(GetProcAddr(gpiod1xLib, 'gpiod_ctxless_set_value'));
  _gpiod_ctxless_set_value_ext := p_gpiod_ctxless_set_value_ext(GetProcAddr(gpiod1xLib, 'gpiod_ctxless_set_value_ext'));
  _gpiod_ctxless_set_value_multiple := p_gpiod_ctxless_set_value_multiple(GetProcAddr(gpiod1xLib, 'gpiod_ctxless_set_value_multiple'));
  _gpiod_ctxless_set_value_multiple_ext := p_gpiod_ctxless_set_value_multiple_ext(GetProcAddr(gpiod1xLib, 'gpiod_ctxless_set_value_multiple_ext'));
  _gpiod_chip_open := p_gpiod_chip_open(GetProcAddr(gpiod1xLib, 'gpiod_chip_open'));
  _gpiod_chip_open_by_name := p_gpiod_chip_open_by_name(GetProcAddr(gpiod1xLib, 'gpiod_chip_open_by_name'));
  _gpiod_chip_open_by_number := p_gpiod_chip_open_by_number(GetProcAddr(gpiod1xLib, 'gpiod_chip_open_by_number'));
  _gpiod_chip_open_by_label := p_gpiod_chip_open_by_label(GetProcAddr(gpiod1xLib, 'gpiod_chip_open_by_label'));
  _gpiod_chip_open_lookup := p_gpiod_chip_open_lookup(GetProcAddr(gpiod1xLib, 'gpiod_chip_open_lookup'));
  _gpiod_chip_close := p_gpiod_chip_close(GetProcAddr(gpiod1xLib, 'gpiod_chip_close'));
  _gpiod_chip_name := p_gpiod_chip_name(GetProcAddr(gpiod1xLib, 'gpiod_chip_name'));
  _gpiod_chip_label := p_gpiod_chip_label(GetProcAddr(gpiod1xLib, 'gpiod_chip_label'));
  _gpiod_chip_num_lines := p_gpiod_chip_num_lines(GetProcAddr(gpiod1xLib, 'gpiod_chip_num_lines'));
  _gpiod_chip_get_line := p_gpiod_chip_get_line(GetProcAddr(gpiod1xLib, 'gpiod_chip_get_line'));
  _gpiod_chip_get_lines := p_gpiod_chip_get_lines(GetProcAddr(gpiod1xLib, 'gpiod_chip_get_lines'));
  _gpiod_chip_get_all_lines := p_gpiod_chip_get_all_lines(GetProcAddr(gpiod1xLib, 'gpiod_chip_get_all_lines'));
  _gpiod_chip_find_line := p_gpiod_chip_find_line(GetProcAddr(gpiod1xLib, 'gpiod_chip_find_line'));
  _gpiod_chip_find_lines := p_gpiod_chip_find_lines(GetProcAddr(gpiod1xLib, 'gpiod_chip_find_lines'));
  _gpiod_line_bulk_init := p_gpiod_line_bulk_init(GetProcAddr(gpiod1xLib, 'gpiod_line_bulk_init'));
  _gpiod_line_bulk_add := p_gpiod_line_bulk_add(GetProcAddr(gpiod1xLib, 'gpiod_line_bulk_add'));
  _gpiod_line_bulk_get_line := p_gpiod_line_bulk_get_line(GetProcAddr(gpiod1xLib, 'gpiod_line_bulk_get_line'));
  _gpiod_line_bulk_num_lines := p_gpiod_line_bulk_num_lines(GetProcAddr(gpiod1xLib, 'gpiod_line_bulk_num_lines'));
  _gpiod_line_offset := p_gpiod_line_offset(GetProcAddr(gpiod1xLib, 'gpiod_line_offset'));
  _gpiod_line_name := p_gpiod_line_name(GetProcAddr(gpiod1xLib, 'gpiod_line_name'));
  _gpiod_line_consumer := p_gpiod_line_consumer(GetProcAddr(gpiod1xLib, 'gpiod_line_consumer'));
  _gpiod_line_direction := p_gpiod_line_direction(GetProcAddr(gpiod1xLib, 'gpiod_line_direction'));
  _gpiod_line_active_state := p_gpiod_line_active_state(GetProcAddr(gpiod1xLib, 'gpiod_line_active_state'));
  _gpiod_line_bias := p_gpiod_line_bias(GetProcAddr(gpiod1xLib, 'gpiod_line_bias'));
  _gpiod_line_is_used := p_gpiod_line_is_used(GetProcAddr(gpiod1xLib, 'gpiod_line_is_used'));
  _gpiod_line_is_open_drain := p_gpiod_line_is_open_drain(GetProcAddr(gpiod1xLib, 'gpiod_line_is_open_drain'));
  _gpiod_line_is_open_source := p_gpiod_line_is_open_source(GetProcAddr(gpiod1xLib, 'gpiod_line_is_open_source'));
  _gpiod_line_update := p_gpiod_line_update(GetProcAddr(gpiod1xLib, 'gpiod_line_update'));
  _gpiod_line_request := p_gpiod_line_request(GetProcAddr(gpiod1xLib, 'gpiod_line_request'));
  _gpiod_line_request_input := p_gpiod_line_request_input(GetProcAddr(gpiod1xLib, 'gpiod_line_request_input'));
  _gpiod_line_request_output := p_gpiod_line_request_output(GetProcAddr(gpiod1xLib, 'gpiod_line_request_output'));
  _gpiod_line_request_rising_edge_events := p_gpiod_line_request_rising_edge_events(GetProcAddr(gpiod1xLib, 'gpiod_line_request_rising_edge_events'));
  _gpiod_line_request_falling_edge_events := p_gpiod_line_request_falling_edge_events(GetProcAddr(gpiod1xLib, 'gpiod_line_request_falling_edge_events'));
  _gpiod_line_request_both_edges_events := p_gpiod_line_request_both_edges_events(GetProcAddr(gpiod1xLib, 'gpiod_line_request_both_edges_events'));
  _gpiod_line_request_input_flags := p_gpiod_line_request_input_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_request_input_flags'));
  _gpiod_line_request_output_flags := p_gpiod_line_request_output_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_request_output_flags'));
  _gpiod_line_request_rising_edge_events_flags := p_gpiod_line_request_rising_edge_events_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_request_rising_edge_events_flags'));
  _gpiod_line_request_falling_edge_events_flags := p_gpiod_line_request_falling_edge_events_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_request_falling_edge_events_flags'));
  _gpiod_line_request_both_edges_events_flags := p_gpiod_line_request_both_edges_events_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_request_both_edges_events_flags'));
  _gpiod_line_request_bulk := p_gpiod_line_request_bulk(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk'));
  _gpiod_line_request_bulk_input := p_gpiod_line_request_bulk_input(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk_input'));
  _gpiod_line_request_bulk_output := p_gpiod_line_request_bulk_output(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk_output'));
  _gpiod_line_request_bulk_rising_edge_events := p_gpiod_line_request_bulk_rising_edge_events(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk_rising_edge_events'));
  _gpiod_line_request_bulk_falling_edge_events := p_gpiod_line_request_bulk_falling_edge_events(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk_falling_edge_events'));
  _gpiod_line_request_bulk_both_edges_events := p_gpiod_line_request_bulk_both_edges_events(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk_both_edges_events'));
  _gpiod_line_request_bulk_input_flags := p_gpiod_line_request_bulk_input_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk_input_flags'));
  _gpiod_line_request_bulk_output_flags := p_gpiod_line_request_bulk_output_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk_output_flags'));
  _gpiod_line_request_bulk_rising_edge_events_flags := p_gpiod_line_request_bulk_rising_edge_events_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk_rising_edge_events_flags'));
  _gpiod_line_request_bulk_falling_edge_events_flags := p_gpiod_line_request_bulk_falling_edge_events_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk_falling_edge_events_flags'));
  _gpiod_line_request_bulk_both_edges_events_flags := p_gpiod_line_request_bulk_both_edges_events_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_request_bulk_both_edges_events_flags'));
  _gpiod_line_get_value := p_gpiod_line_get_value(GetProcAddr(gpiod1xLib, 'gpiod_line_get_value'));
  _gpiod_line_get_value_bulk := p_gpiod_line_get_value_bulk(GetProcAddr(gpiod1xLib, 'gpiod_line_get_value_bulk'));
  _gpiod_line_set_value := p_gpiod_line_set_value(GetProcAddr(gpiod1xLib, 'gpiod_line_set_value'));
  _gpiod_line_set_value_bulk := p_gpiod_line_set_value_bulk(GetProcAddr(gpiod1xLib, 'gpiod_line_set_value_bulk'));
  _gpiod_line_set_config := p_gpiod_line_set_config(GetProcAddr(gpiod1xLib, 'gpiod_line_set_config'));
  _gpiod_line_set_config_bulk := p_gpiod_line_set_config_bulk(GetProcAddr(gpiod1xLib, 'gpiod_line_set_config_bulk'));
  _gpiod_line_set_flags := p_gpiod_line_set_flags(GetProcAddr(gpiod1xLib, 'gpiod_line_set_flags'));
  _gpiod_line_set_flags_bulk := p_gpiod_line_set_flags_bulk(GetProcAddr(gpiod1xLib, 'gpiod_line_set_flags_bulk'));
  _gpiod_line_set_direction_input := p_gpiod_line_set_direction_input(GetProcAddr(gpiod1xLib, 'gpiod_line_set_direction_input'));
  _gpiod_line_set_direction_input_bulk := p_gpiod_line_set_direction_input_bulk(GetProcAddr(gpiod1xLib, 'gpiod_line_set_direction_input_bulk'));
  _gpiod_line_set_direction_output := p_gpiod_line_set_direction_output(GetProcAddr(gpiod1xLib, 'gpiod_line_set_direction_output'));
  _gpiod_line_set_direction_output_bulk := p_gpiod_line_set_direction_output_bulk(GetProcAddr(gpiod1xLib, 'gpiod_line_set_direction_output_bulk'));
  _gpiod_line_event_wait := p_gpiod_line_event_wait(GetProcAddr(gpiod1xLib, 'gpiod_line_event_wait'));
  _gpiod_line_event_wait_bulk := p_gpiod_line_event_wait_bulk(GetProcAddr(gpiod1xLib, 'gpiod_line_event_wait_bulk'));
  _gpiod_line_event_read := p_gpiod_line_event_read(GetProcAddr(gpiod1xLib, 'gpiod_line_event_read'));
  _gpiod_line_event_read_multiple := p_gpiod_line_event_read_multiple(GetProcAddr(gpiod1xLib, 'gpiod_line_event_read_multiple'));
  _gpiod_line_release := p_gpiod_line_release(GetProcAddr(gpiod1xLib, 'gpiod_line_release'));
  _gpiod_line_release_bulk := p_gpiod_line_release_bulk(GetProcAddr(gpiod1xLib, 'gpiod_line_release_bulk'));
  _gpiod_line_is_requested := p_gpiod_line_is_requested(GetProcAddr(gpiod1xLib, 'gpiod_line_is_requested'));
  _gpiod_line_is_free := p_gpiod_line_is_free(GetProcAddr(gpiod1xLib, 'gpiod_line_is_free'));
  _gpiod_version_string := p_gpiod_version_string(GetProcAddr(gpiod1xLib, 'gpiod_version_string'));
end;

procedure Cleargpiod1xEntryPoints;
begin
  _gpiod_ctxless_get_value := nil;
  _gpiod_ctxless_get_value_ext := nil;
  _gpiod_ctxless_get_value_multiple := nil;
  _gpiod_ctxless_get_value_multiple_ext := nil;
  _gpiod_ctxless_set_value := nil;
  _gpiod_ctxless_set_value_ext := nil;
  _gpiod_ctxless_set_value_multiple := nil;
  _gpiod_ctxless_set_value_multiple_ext := nil;
  _gpiod_chip_open := nil;
  _gpiod_chip_open_by_name := nil;
  _gpiod_chip_open_by_number := nil;
  _gpiod_chip_open_by_label := nil;
  _gpiod_chip_open_lookup := nil;
  _gpiod_chip_close := nil;
  _gpiod_chip_name := nil;
  _gpiod_chip_label := nil;
  _gpiod_chip_num_lines := nil;
  _gpiod_chip_get_line := nil;
  _gpiod_chip_get_lines := nil;
  _gpiod_chip_get_all_lines := nil;
  _gpiod_chip_find_line := nil;
  _gpiod_chip_find_lines := nil;
  _gpiod_line_bulk_init := nil;
  _gpiod_line_bulk_add := nil;
  _gpiod_line_bulk_get_line := nil;
  _gpiod_line_bulk_num_lines := nil;
  _gpiod_line_offset := nil;
  _gpiod_line_name := nil;
  _gpiod_line_consumer := nil;
  _gpiod_line_direction := nil;
  _gpiod_line_active_state := nil;
  _gpiod_line_bias := nil;
  _gpiod_line_is_used := nil;
  _gpiod_line_is_open_drain := nil;
  _gpiod_line_is_open_source := nil;
  _gpiod_line_update := nil;
  _gpiod_line_request := nil;
  _gpiod_line_request_input := nil;
  _gpiod_line_request_output := nil;
  _gpiod_line_request_rising_edge_events := nil;
  _gpiod_line_request_falling_edge_events := nil;
  _gpiod_line_request_both_edges_events := nil;
  _gpiod_line_request_input_flags := nil;
  _gpiod_line_request_output_flags := nil;
  _gpiod_line_request_rising_edge_events_flags := nil;
  _gpiod_line_request_falling_edge_events_flags := nil;
  _gpiod_line_request_both_edges_events_flags := nil;
  _gpiod_line_request_bulk := nil;
  _gpiod_line_request_bulk_input := nil;
  _gpiod_line_request_bulk_output := nil;
  _gpiod_line_request_bulk_rising_edge_events := nil;
  _gpiod_line_request_bulk_falling_edge_events := nil;
  _gpiod_line_request_bulk_both_edges_events := nil;
  _gpiod_line_request_bulk_input_flags := nil;
  _gpiod_line_request_bulk_output_flags := nil;
  _gpiod_line_request_bulk_rising_edge_events_flags := nil;
  _gpiod_line_request_bulk_falling_edge_events_flags := nil;
  _gpiod_line_request_bulk_both_edges_events_flags := nil;
  _gpiod_line_get_value := nil;
  _gpiod_line_get_value_bulk := nil;
  _gpiod_line_set_value := nil;
  _gpiod_line_set_value_bulk := nil;
  _gpiod_line_set_config := nil;
  _gpiod_line_set_config_bulk := nil;
  _gpiod_line_set_flags := nil;
  _gpiod_line_set_flags_bulk := nil;
  _gpiod_line_set_direction_input := nil;
  _gpiod_line_set_direction_input_bulk := nil;
  _gpiod_line_set_direction_output := nil;
  _gpiod_line_set_direction_output_bulk := nil;
  _gpiod_line_event_wait := nil;
  _gpiod_line_event_wait_bulk := nil;
  _gpiod_line_event_read := nil;
  _gpiod_line_event_read_multiple := nil;
  _gpiod_line_release := nil;
  _gpiod_line_release_bulk := nil;
  _gpiod_line_is_requested := nil;
  _gpiod_line_is_free := nil;
  _gpiod_version_string := nil;
end;

function Initgpiod1xInterface(const aLibs : array of String): boolean;
begin
  Result := Isgpiod1xloaded;
  if Result then
    exit;
  Result := LoadLibraries(aLibs);
  if not Result then
  begin
    UnloadLibraries;
    Exit;
  end;
  Loadgpiod1xEntryPoints;
  gpiod1xloaded := True;
  Result := True;
end;

function Destroygpiod1xInterface: boolean;
begin
  Result := not Isgpiod1xloaded;
  if Result then
    exit;
  Cleargpiod1xEntryPoints;
  UnloadLibraries;
  Result := True;
end;


function gpiod_ctxless_get_value(device: PAnsiChar;
                                 offset: Cardinal;
                                 active_low: cbool;
                                 consumer: PAnsiChar) : cint;
begin
  if Assigned(_gpiod_ctxless_get_value) then
    Result := _gpiod_ctxless_get_value(device, offset, active_low, consumer)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_ctxless_get_value_ext(device: PAnsichar;
                                     offset: Cardinal;
                                     active_low: cbool;
                                     consumer: PAnsiChar;
                                     flags: cint) : cint;
begin
  if Assigned(_gpiod_ctxless_get_value_ext) then
    Result := _gpiod_ctxless_get_value_ext(device, offset, active_low, consumer, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_ctxless_get_value_multiple(device: PAnsiChar;
                                          offsets: PCardinal;
                                          values: Pcint;
                                          num_lines: Cardinal;
                                          active_low: cbool;
                                          consumer: PAnsiChar) : cint;
begin
  if Assigned(_gpiod_ctxless_get_value_multiple) then
    Result := _gpiod_ctxless_get_value_multiple(device, offsets, values, num_lines, active_low, consumer)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_ctxless_get_value_multiple_ext(device: PAnsiChar;
                                              offsets: PCardinal;
                                              values: Pcint;
                                              num_lines: Cardinal;
                                              active_low: cbool;
                                              consumer: PAnsiChar;
                                              flags: cint) : cint;
begin
  if Assigned(_gpiod_ctxless_get_value_multiple_ext) then
    Result := _gpiod_ctxless_get_value_multiple_ext(device, offsets, values, num_lines, active_low, consumer, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_ctxless_set_value(device: PAnsiChar;
                                 offset: Cardinal;
                                 value: cint;
                                 active_low: cbool;
                                 consumer: PAnsiChar;
                                 cb: pgpiod_ctxless_set_value_cb;
                                 data: Pointer) : cint;
begin
  if Assigned(_gpiod_ctxless_set_value) then
    Result := _gpiod_ctxless_set_value(device, offset, value, active_low, consumer, cb, data)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_ctxless_set_value_ext(device: PAnsiChar;
                                     offset: Cardinal;
                                     value: cint;
                                     active_low: cbool;
                                     consumer: PAnsiChar;
                                     cb: pgpiod_ctxless_set_value_cb;
                                     data: Pointer;
                                     flags: cint) : cint;
begin
  if Assigned(_gpiod_ctxless_set_value_ext) then
    Result := _gpiod_ctxless_set_value_ext(device, offset, value, active_low, consumer, cb, data, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_ctxless_set_value_multiple(device: PAnsiChar;
                                          offsets: PCardinal;
                                          values: pcint;
                                          num_lines: Cardinal;
                                          active_low: cbool;
                                          consumer: PAnsiChar;
                                          cb: pgpiod_ctxless_set_value_cb;
                                          data: Pointer) : cint;
begin
  if Assigned(_gpiod_ctxless_set_value_multiple) then
    Result := _gpiod_ctxless_set_value_multiple(device, offsets, values, num_lines, active_low, consumer, cb, data)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_ctxless_set_value_multiple_ext(device: PAnsiChar;
                                              offsets: PCardinal;
                                              values: pcint;
                                              num_lines: Cardinal;
                                              active_low: cbool;
                                              consumer: PAnsiChar;
                                              cb: pgpiod_ctxless_set_value_cb;
                                              data: Pointer;
                                              flags: cint) : cint;
begin
  if Assigned(_gpiod_ctxless_set_value_multiple_ext) then
    Result := _gpiod_ctxless_set_value_multiple_ext(device, offsets, values, num_lines, active_low, consumer, cb, data, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_chip_open(path: PAnsiChar) : pgpiod_chip;
begin
  if Assigned(_gpiod_chip_open) then
    Result := _gpiod_chip_open(path)
  else
    Result := nil;
end;

function gpiod_chip_open_by_name(name: pansichar) : pgpiod_chip;
begin
  if Assigned(_gpiod_chip_open_by_name) then
    Result := _gpiod_chip_open_by_name(name)
  else
    Result := nil;
end;

function gpiod_chip_open_by_number(num: Cardinal) : pgpiod_chip;
begin
  if Assigned(_gpiod_chip_open_by_number) then
    Result := _gpiod_chip_open_by_number(num)
  else
    Result := nil;
end;

function gpiod_chip_open_by_label(alabel: PAnsiChar) : pgpiod_chip;
begin
  if Assigned(_gpiod_chip_open_by_label) then
    Result := _gpiod_chip_open_by_label(alabel)
  else
    Result := nil;
end;

function gpiod_chip_open_lookup(descr: PAnsiChar) : pgpiod_chip;
begin
  if Assigned(_gpiod_chip_open_lookup) then
    Result := _gpiod_chip_open_lookup(descr)
  else
    Result := nil;
end;

procedure gpiod_chip_close(chip: pgpiod_chip);
begin
  if Assigned(_gpiod_chip_close) then
    _gpiod_chip_close(chip);
end;

function gpiod_chip_name(chip: pgpiod_chip) : PAnsiChar;
begin
  if Assigned(_gpiod_chip_name) then
    Result := _gpiod_chip_name(chip)
  else
    Result := nil;
end;

function gpiod_chip_label(chip: pgpiod_chip) : PAnsiChar;
begin
  if Assigned(_gpiod_chip_label) then
    Result := _gpiod_chip_label(chip)
  else
    Result := nil;
end;

function gpiod_chip_num_lines(chip: pgpiod_chip) : Cardinal;
begin
  if Assigned(_gpiod_chip_num_lines) then
    Result := _gpiod_chip_num_lines(chip)
  else
    Result := 0;
end;

function gpiod_chip_get_line(chip: pgpiod_chip;
                             offset: Cardinal) : pgpiod_line;
begin
  if Assigned(_gpiod_chip_get_line) then
    Result := _gpiod_chip_get_line(chip, offset)
  else
    Result := nil;
end;

function gpiod_chip_get_lines(chip: pgpiod_chip;
                              offsets: PCardinal;
                              num_offsets: Cardinal;
                              bulk: pgpiod_line_bulk) : cint;
begin
  if Assigned(_gpiod_chip_get_lines) then
    Result := _gpiod_chip_get_lines(chip, offsets, num_offsets, bulk)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_chip_get_all_lines(chip: pgpiod_chip;
                                  bulk: pgpiod_line_bulk) : cint;
begin
  if Assigned(_gpiod_chip_get_all_lines) then
    Result := _gpiod_chip_get_all_lines(chip, bulk)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_chip_find_line(chip: pgpiod_chip;
                              name: PAnsiChar) : pgpiod_line;
begin
  if Assigned(_gpiod_chip_find_line) then
    Result := _gpiod_chip_find_line(chip, name)
  else
    Result := nil;
end;

function gpiod_chip_find_lines(chip: pgpiod_chip;
                               names: PPAnsiChar;
                               bulk: pgpiod_line_bulk) : cint;
begin
  if Assigned(_gpiod_chip_find_lines) then
    Result := _gpiod_chip_find_lines(chip, names, bulk)
  else
    Result := GPIOD_ERROR;
end;

procedure gpiod_line_bulk_init(bulk: pgpiod_line_bulk);
begin
  if Assigned(_gpiod_line_bulk_init) then
    _gpiod_line_bulk_init(bulk);
end;

procedure gpiod_line_bulk_add(bulk: pgpiod_line_bulk;
                              line: pgpiod_line);
begin
  if Assigned(_gpiod_line_bulk_add) then
    _gpiod_line_bulk_add(bulk, line);
end;

function gpiod_line_bulk_get_line(bulk: pgpiod_line_bulk;
                                  offset: Cardinal) : pgpiod_line;
begin
  if Assigned(_gpiod_line_bulk_get_line) then
    Result := _gpiod_line_bulk_get_line(bulk, offset)
  else
    Result := nil;
end;

function gpiod_line_bulk_num_lines(bulk: pgpiod_line_bulk) : Cardinal;
begin
  if Assigned(_gpiod_line_bulk_num_lines) then
    Result := _gpiod_line_bulk_num_lines(bulk)
  else
    Result := 0;
end;

function gpiod_line_offset(line: pgpiod_line) : Cardinal;
begin
  if Assigned(_gpiod_line_offset) then
    Result := _gpiod_line_offset(line)
  else
    Result := 0;
end;

function gpiod_line_name(line: pgpiod_line) : PAnsiChar;
begin
  if Assigned(_gpiod_line_name) then
    Result := _gpiod_line_name(line)
  else
    Result := nil;
end;

function gpiod_line_consumer(line: pgpiod_line) : PAnsiChar;
begin
  if Assigned(_gpiod_line_consumer) then
    Result := _gpiod_line_consumer(line)
  else
    Result := nil;
end;

function gpiod_line_direction(line: pgpiod_line) : cint;
begin
  if Assigned(_gpiod_line_direction) then
    Result := _gpiod_line_direction(line)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_active_state(line: pgpiod_line) : cint;
begin
  if Assigned(_gpiod_line_active_state) then
    Result := _gpiod_line_active_state(line)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_bias(line: pgpiod_line) : cint;
begin
  if Assigned(_gpiod_line_bias) then
    Result := _gpiod_line_bias(line)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_is_used(line: pgpiod_line) : cbool;
begin
  if Assigned(_gpiod_line_is_used) then
    Result := _gpiod_line_is_used(line)
  else
    Result := false;
end;

function gpiod_line_is_open_drain(line: pgpiod_line) : cbool;
begin
  if Assigned(_gpiod_line_is_open_drain) then
    Result := _gpiod_line_is_open_drain(line)
  else
    Result := false;
end;

function gpiod_line_is_open_source(line: pgpiod_line) : cbool;
begin
  if Assigned(_gpiod_line_is_open_source) then
    Result := _gpiod_line_is_open_source(line)
  else
    Result := false;
end;

function gpiod_line_update(line: pgpiod_line) : cint;
begin
  if Assigned(_gpiod_line_update) then
    Result := _gpiod_line_update(line)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request(line: pgpiod_line;
                            config: pgpiod_line_request_config;
                            default_val: cint) : cint;
begin
  if Assigned(_gpiod_line_request) then
    Result := _gpiod_line_request(line, config, default_val)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_input(line: pgpiod_line;
                                  consumer: PAnsiChar) : cint;
begin
  if Assigned(_gpiod_line_request_input) then
    Result := _gpiod_line_request_input(line, consumer)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_output(line: pgpiod_line;
                                   consumer: PAnsiChar;
                                   default_val: cint) : cint;
begin
  if Assigned(_gpiod_line_request_output) then
    Result := _gpiod_line_request_output(line, consumer, default_val)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_rising_edge_events(line: pgpiod_line;
                                               consumer: PAnsiChar) : cint;
begin
  if Assigned(_gpiod_line_request_rising_edge_events) then
    Result := _gpiod_line_request_rising_edge_events(line, consumer)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_falling_edge_events(line: pgpiod_line;
                                                consumer: PAnsiChar) : cint;
begin
  if Assigned(_gpiod_line_request_falling_edge_events) then
    Result := _gpiod_line_request_falling_edge_events(line, consumer)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_both_edges_events(line: pgpiod_line;
                                              consumer: PAnsiChar) : cint;
begin
  if Assigned(_gpiod_line_request_both_edges_events) then
    Result := _gpiod_line_request_both_edges_events(line, consumer)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_input_flags(line: pgpiod_line;
                                        consumer: PAnsiChar;
                                        flags: cint) : cint;
begin
  if Assigned(_gpiod_line_request_input_flags) then
    Result := _gpiod_line_request_input_flags(line, consumer, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_output_flags(line: pgpiod_line;
                                         consumer: PAnsiChar;
                                         flags: cint;
                                         default_val: cint) : cint;
begin
  if Assigned(_gpiod_line_request_output_flags) then
    Result := _gpiod_line_request_output_flags(line, consumer, flags, default_val)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_rising_edge_events_flags(line: pgpiod_line;
                                                     consumer: PAnsiChar;
                                                     flags: cint) : cint;
begin
  if Assigned(_gpiod_line_request_rising_edge_events_flags) then
    Result := _gpiod_line_request_rising_edge_events_flags(line, consumer, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_falling_edge_events_flags(line: pgpiod_line;
                                                      consumer: PAnsiChar;
                                                      flags: cint) : cint;
begin
  if Assigned(_gpiod_line_request_falling_edge_events_flags) then
    Result := _gpiod_line_request_falling_edge_events_flags(line, consumer, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_both_edges_events_flags(line: pgpiod_line;
                                                    consumer: PAnsiChar;
                                                    flags: cint) : cint;
begin
  if Assigned(_gpiod_line_request_both_edges_events_flags) then
    Result := _gpiod_line_request_both_edges_events_flags(line, consumer, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk(bulk: pgpiod_line_bulk;
                                 config: pgpiod_line_request_config;
                                 default_vals: pcint) : cint;
begin
  if Assigned(_gpiod_line_request_bulk) then
    Result := _gpiod_line_request_bulk(bulk, config, default_vals)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_input(bulk: pgpiod_line_bulk;
                                       consumer: PAnsichar) : cint;
begin
  if Assigned(_gpiod_line_request_bulk_input) then
    Result := _gpiod_line_request_bulk_input(bulk, consumer)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_output(bulk: pgpiod_line_bulk;
                                        consumer: PAnsichar;
                                        default_vals: pcint) : cint;
begin
  if Assigned(_gpiod_line_request_bulk_output) then
    Result := _gpiod_line_request_bulk_output(bulk, consumer, default_vals)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_rising_edge_events(bulk: pgpiod_line_bulk;
                                                    consumer: PAnsichar) : cint;
begin
  if Assigned(_gpiod_line_request_bulk_rising_edge_events) then
    Result := _gpiod_line_request_bulk_rising_edge_events(bulk, consumer)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_falling_edge_events(bulk: pgpiod_line_bulk;
                                                     consumer: PAnsichar) : cint;
begin
  if Assigned(_gpiod_line_request_bulk_falling_edge_events) then
    Result := _gpiod_line_request_bulk_falling_edge_events(bulk, consumer)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_both_edges_events(bulk: pgpiod_line_bulk;
                                                   consumer: PAnsichar) : cint;
begin
  if Assigned(_gpiod_line_request_bulk_both_edges_events) then
    Result := _gpiod_line_request_bulk_both_edges_events(bulk, consumer)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_input_flags(bulk: pgpiod_line_bulk;
                                             consumer: PAnsichar;
                                             flags: cint) : cint;
begin
  if Assigned(_gpiod_line_request_bulk_input_flags) then
    Result := _gpiod_line_request_bulk_input_flags(bulk, consumer, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_output_flags(bulk: pgpiod_line_bulk;
                                              consumer: PAnsichar;
                                              flags: cint;
                                              default_vals: pcint) : cint;
begin
  if Assigned(_gpiod_line_request_bulk_output_flags) then
    Result := _gpiod_line_request_bulk_output_flags(bulk, consumer, flags, default_vals)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_rising_edge_events_flags(bulk: pgpiod_line_bulk;
                                                          consumer: PAnsichar;
                                                          flags: cint) : cint;
begin
  if Assigned(_gpiod_line_request_bulk_rising_edge_events_flags) then
    Result := _gpiod_line_request_bulk_rising_edge_events_flags(bulk, consumer, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_falling_edge_events_flags(bulk: pgpiod_line_bulk;
                                                           consumer: PAnsiChar;
                                                           flags: cint) : cint;
begin
  if Assigned(_gpiod_line_request_bulk_falling_edge_events_flags) then
    Result := _gpiod_line_request_bulk_falling_edge_events_flags(bulk, consumer, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_both_edges_events_flags(bulk: pgpiod_line_bulk;
                                                         consumer: PAnsiChar;
                                                         flags: cint) : cint;
begin
  if Assigned(_gpiod_line_request_bulk_both_edges_events_flags) then
    Result := _gpiod_line_request_bulk_both_edges_events_flags(bulk, consumer, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_get_value(line: pgpiod_line) : cint;
begin
  if Assigned(_gpiod_line_get_value) then
    Result := _gpiod_line_get_value(line)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_get_value_bulk(bulk: pgpiod_line_bulk;
                                   values: Pcint) : cint;
begin
  if Assigned(_gpiod_line_get_value_bulk) then
    Result := _gpiod_line_get_value_bulk(bulk, values)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_set_value(line: pgpiod_line;
                              value: cint) : cint;
begin
  if Assigned(_gpiod_line_set_value) then
    Result := _gpiod_line_set_value(line, value)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_set_value_bulk(bulk: pgpiod_line_bulk;
                                   values: Pcint) : cint;
begin
  if Assigned(_gpiod_line_set_value_bulk) then
    Result := _gpiod_line_set_value_bulk(bulk, values)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_set_config(line: pgpiod_line;
                               direction: cint;
                               flags: cint;
                               value: cint) : cint;
begin
  if Assigned(_gpiod_line_set_config) then
    Result := _gpiod_line_set_config(line, direction, flags, value)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_set_config_bulk(bulk: pgpiod_line_bulk;
                                    direction: cint;
                                    flags: cint;
                                    values: Pcint) : cint;
begin
  if Assigned(_gpiod_line_set_config_bulk) then
    Result := _gpiod_line_set_config_bulk(bulk, direction, flags, values)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_set_flags(line: pgpiod_line;
                              flags: cint) : cint;
begin
  if Assigned(_gpiod_line_set_flags) then
    Result := _gpiod_line_set_flags(line, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_set_flags_bulk(bulk: pgpiod_line_bulk;
                                   flags: cint) : cint;
begin
  if Assigned(_gpiod_line_set_flags_bulk) then
    Result := _gpiod_line_set_flags_bulk(bulk, flags)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_set_direction_input(line: pgpiod_line) : cint;
begin
  if Assigned(_gpiod_line_set_direction_input) then
    Result := _gpiod_line_set_direction_input(line)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_set_direction_input_bulk(bulk: pgpiod_line_bulk) : cint;
begin
  if Assigned(_gpiod_line_set_direction_input_bulk) then
    Result := _gpiod_line_set_direction_input_bulk(bulk)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_set_direction_output(line: pgpiod_line;
                                         value: cint) : cint;
begin
  if Assigned(_gpiod_line_set_direction_output) then
    Result := _gpiod_line_set_direction_output(line, value)
  else
    Result := 0;
end;

function gpiod_line_set_direction_output_bulk(bulk: pgpiod_line_bulk;
                                              values: Pcint) : cint;
begin
  if Assigned(_gpiod_line_set_direction_output_bulk) then
    Result := _gpiod_line_set_direction_output_bulk(bulk, values)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_event_wait(line: pgpiod_line;
                               timeout: Ptimespec) : cint;
begin
  if Assigned(_gpiod_line_event_wait) then
    Result := _gpiod_line_event_wait(line, timeout)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_event_wait_bulk(line: pgpiod_line_bulk;
                                    timeout: Ptimespec;
                                    event_bulk: pgpiod_line_bulk) : cint;
begin
  if Assigned(_gpiod_line_event_wait_bulk) then
    Result := _gpiod_line_event_wait_bulk(line, timeout, event_bulk)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_event_read(line: pgpiod_line;
                               event: pgpiod_line_event) : cint;
begin
  if Assigned(_gpiod_line_event_read) then
    Result := _gpiod_line_event_read(line, event)
  else
    Result := GPIOD_ERROR;
end;

function gpiod_line_event_read_multiple(line: pgpiod_line;
                                        events: pgpiod_line_event;
                                        num_events: Cardinal) : cint;
begin
  if Assigned(_gpiod_line_event_read_multiple) then
    Result := _gpiod_line_event_read_multiple(line, events, num_events)
  else
    Result := GPIOD_ERROR;
end;

procedure gpiod_line_release(line: pgpiod_line);
begin
  if Assigned(_gpiod_line_release) then
    _gpiod_line_release(line);
end;

procedure gpiod_line_release_bulk(bulk: pgpiod_line_bulk);
begin
  if Assigned(_gpiod_line_release_bulk) then
    _gpiod_line_release_bulk(bulk);
end;

function gpiod_line_is_requested(line: pgpiod_line) : cbool;
begin
  if Assigned(_gpiod_line_is_requested) then
    Result := _gpiod_line_is_requested(line)
  else
    Result := false;
end;

function gpiod_line_is_free(line: pgpiod_line) : cbool;
begin
  if Assigned(_gpiod_line_is_free) then
    Result := _gpiod_line_is_free(line)
  else
    Result := false;
end;

function gpiod_version_string() : PAnsiChar;
begin
  if Assigned(_gpiod_version_string) then
    Result := _gpiod_version_string()
  else
    Result := nil;
end;

end.
