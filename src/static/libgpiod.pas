(******************************************************************************)
(*                              libGPIOD_lite                                 *)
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

unit libgpiod;

interface

uses ctypes;

{$IFDEF FPC}
{$IFDEF LINUX}
{$ifdef UseGPIOD}
const
  GPIOLib = 'libgpiod.so';
{$else}
  {$define gpiod_stub_only}
{$endif}
{$else}
  {$define gpiod_stub_only}
{$endif}

{$PACKRECORDS C}
{$ENDIF}

Const  
  GPIOD_LINE_BULK_MAX_LINES = 64; // Maximum number of GPIO lines that can be requested at once.

Type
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
 * @return 0 or 1 (GPIO value) if the operation succeeds, -1 on error.
}
function gpiod_ctxless_get_value(device : PAnsiChar;
                                 offset : Cardinal;
                                 active_low : cbool;
                                 consumer : PAnsiChar): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read current value from a single GPIO line.
 * @param device Name, path, number or label of the gpiochip.
 * @param offset Offset of the GPIO line.
 * @param active_low The active state of this line - true if low.
 * @param consumer Name of the consumer.
 * @param flags The flags for the line.
 * @return 0 or 1 (GPIO value) if the operation succeeds, -1 on error.
}
function gpiod_ctxless_get_value_ext(device : PAnsichar;
                                     offset : Cardinal;
                                     active_low : cbool;
                                     consumer : PAnsiChar;
                                     flags : cint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read current values from a set of GPIO lines.
 * @param device Name, path, number or label of the gpiochip.
 * @param offsets Array of offsets of lines whose values should be read.
 * @param values Buffer in which the values will be stored.
 * @param num_lines Number of lines, must be > 0.
 * @param active_low The active state of the lines - true if low.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on error.
 }
function gpiod_ctxless_get_value_multiple(device : PAnsiChar;
                                          offsets : PCardinal;
                                          values : Pcint;
                                          num_lines : Cardinal;
                                          active_low : cbool;
                                          consumer : PAnsiChar) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read current values from a set of GPIO lines.
 * @param device Name, path, number or label of the gpiochip.
 * @param offsets Array of offsets of lines whose values should be read.
 * @param values Buffer in which the values will be stored.
 * @param num_lines Number of lines, must be > 0.
 * @param active_low The active state of this line - true if low.
 * @param consumer Name of the consumer.
 * @param flags The flags for the lines.
 * @return 0 if the operation succeeds, -1 on error.
 }
function gpiod_ctxless_get_value_multiple_ext(device : PAnsiChar;
                                              offsets : PCardinal;
                                              values : Pcint;
                                              num_lines : Cardinal;
                                              active_low : cbool;
                                              consumer : PAnsiChar;
                                              flags : cint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 * @return 0 if the operation succeeds, -1 on error.
}
function gpiod_ctxless_set_value(device : PAnsiChar;
                                 offset : Cardinal;
                                 value : cint;
                                 active_low : cbool;
                                 consumer : PAnsiChar;
                                 cb : pgpiod_ctxless_set_value_cb;
                                 data : Pointer) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}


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
 * @return 0 if the operation succeeds, -1 on error.
}
function gpiod_ctxless_set_value_ext(device : PAnsiChar; 
                                     offset : Cardinal;
                                     value : cint;
                                     active_low : cbool;
                                     consumer : PAnsiChar;
                                     cb : pgpiod_ctxless_set_value_cb;
                                     data : Pointer;
                                     flags : cint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 * @return 0 if the operation succeeds, -1 on error.
}
function gpiod_ctxless_set_value_multiple(device : PAnsiChar;
                                          offsets : PCardinal;
                                          values : pcint;
                                          num_lines : Cardinal;
                                          active_low : cbool;
                                          consumer : PAnsiChar;
                                          cb : pgpiod_ctxless_set_value_cb;
                                          data : Pointer) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 * @return 0 if the operation succeeds, -1 on error.
}
function gpiod_ctxless_set_value_multiple_ext(device : PAnsiChar;
                                              offsets : PCardinal;
                                              values : pcint;
                                              num_lines : Cardinal;
                                              active_low : cbool;
                                              consumer : PAnsiChar;
                                              cb : pgpiod_ctxless_set_value_cb;
                                              data : Pointer;
                                              flags : cint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Open a gpiochip by path.
 * @param path Path to the gpiochip device file.
 * @return GPIO chip handle or NULL if an error occurred.
}
function gpiod_chip_open(path : PAnsiChar) : pgpiod_chip; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
   * @brief Open a gpiochip by name.
   * @param name Name of the gpiochip to open.
   * @return GPIO chip handle or NULL if an error occurred.
   *
   * This routine appends name to '/dev/' to create the path.
}
function gpiod_chip_open_by_name(name : pansichar) : pgpiod_chip; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Open a gpiochip by number.
 * @param num Number of the gpiochip.
 * @return GPIO chip handle or NULL if an error occurred.
 *
 * This routine appends num to '/dev/gpiochip' to create the path.
}
function gpiod_chip_open_by_number(num : Cardinal) : pgpiod_chip;  cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Open a gpiochip by label.
 * @param label Label of the gpiochip to open.
 * @return GPIO chip handle or NULL if the chip with given label was not found
 *         or an error occured.
 * @note If the chip cannot be found but no other error occurred, errno is set
 *       to ENOENT.
}
function gpiod_chip_open_by_label(alabel : PAnsiChar) : pgpiod_chip; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Open a gpiochip based on the best guess what the path is.
 * @param descr String describing the gpiochip.
 * @return GPIO chip handle or NULL if an error occurred.
 *
 * This routine tries to figure out whether the user passed it the path to the
 * GPIO chip, its name, label or number as a string. Then it tries to open it
 * using one of the gpiod_chip_open** variants.
}
function gpiod_chip_open_lookup(descr : PAnsiChar) : pgpiod_chip; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Close a GPIO chip handle and release all allocated resources.
 * @param chip The GPIO chip object.
 }
procedure gpiod_chip_close(chip : pgpiod_chip); cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Get the GPIO chip name as represented in the kernel.
 * @param chip The GPIO chip object.
 * @return Pointer to a human-readable string containing the chip name.
}
function gpiod_chip_name(chip : pgpiod_chip) : PAnsiChar; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Get the GPIO chip label as represented in the kernel.
 * @param chip The GPIO chip object.
 * @return Pointer to a human-readable string containing the chip label.
}
function gpiod_chip_label(chip : pgpiod_chip) : PAnsiChar; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Get the number of GPIO lines exposed by this chip.
 * @param chip The GPIO chip object.
 * @return Number of GPIO lines.
}
function gpiod_chip_num_lines(chip : pgpiod_chip) : Cardinal; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Get the handle to the GPIO line at given offset.
 * @param chip The GPIO chip object.
 * @param offset The offset of the GPIO line.
 * @return Pointer to the GPIO line handle or NULL if an error occured.
 }
function gpiod_chip_get_line(chip : pgpiod_chip; offset : Cardinal) : pgpiod_line; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Retrieve a set of lines and store them in a line bulk object.
 * @param chip The GPIO chip object.
 * @param offsets Array of offsets of lines to retrieve.
 * @param num_offsets Number of lines to retrieve.
 * @param bulk Line bulk object in which to store the line handles.
 * @return 0 on success, -1 on error.
}
function gpiod_chip_get_lines(chip : pgpiod_chip;
                              offsets : PCardinal;
                              num_offsets : Cardinal;
                              bulk : pgpiod_line_bulk) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Retrieve all lines exposed by a chip and store them in a bulk object.
 * @param chip The GPIO chip object.
 * @param bulk Line bulk object in which to store the line handles.
 * @return 0 on success, -1 on error.
}
function gpiod_chip_get_all_lines(chip : pgpiod_chip;
                                  bulk : pgpiod_line_bulk) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 *            line with given name.
}
function gpiod_chip_find_line(chip : pgpiod_chip;
                              name : PAnsiChar) : pgpiod_line; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 *            line with given name.
}
function gpiod_chip_find_lines(chip : pgpiod_chip;
                               names : PPAnsiChar;
                               bulk : pgpiod_line_bulk) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Initialize a GPIO bulk object.
 * @param bulk Line bulk object.
 *
 * This routine simply sets the internally held number of lines to 0.
}
procedure gpiod_line_bulk_init(bulk : pgpiod_line_bulk); cdecl;

{
 * @brief Add a single line to a GPIO bulk object.
 * @param bulk Line bulk object.
 * @param line Line to add.
}
procedure gpiod_line_bulk_add(bulk : pgpiod_line_bulk;
                              line : pgpiod_line); cdecl;

{
 * @brief Retrieve the line handle from a line bulk object at given offset.
 * @param bulk Line bulk object.
 * @param offset Line offset.
 * @return Line handle at given offset.
}
function gpiod_line_bulk_get_line(bulk : pgpiod_line_bulk;
                                  offset : Cardinal) : pgpiod_line; cdecl;

{
 * @brief Retrieve the number of GPIO lines held by this line bulk object.
 * @param bulk Line bulk object.
 * @return Number of lines held by this line bulk.
}
function gpiod_line_bulk_num_lines(bulk : pgpiod_line_bulk) : Cardinal; cdecl;

{
 * @brief Read the GPIO line offset.
 * @param line GPIO line object.
 * @return Line offset.
}
function gpiod_line_offset(line : pgpiod_line) : Cardinal; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read the GPIO line name.
 * @param line GPIO line object.
 * @return Name of the GPIO line as it is represented in the kernel. This
 *         routine returns a pointer to a null-terminated string or NULL if
 *         the line is unnamed.
}
function gpiod_line_name(line : pgpiod_line) : PAnsiChar; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read the GPIO line consumer name.
 * @param line GPIO line object.
 * @return Name of the GPIO consumer name as it is represented in the
 *         kernel. This routine returns a pointer to a null-terminated string
 *         or NULL if the line is not used.
}
function gpiod_line_consumer(line : pgpiod_line) : PAnsiChar; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read the GPIO line direction setting.
 * @param line GPIO line object.
 * @return Returns GPIOD_LINE_DIRECTION_INPUT or GPIOD_LINE_DIRECTION_OUTPUT.
}
function gpiod_line_direction(line : pgpiod_line) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read the GPIO line active state setting.
 * @param line GPIO line object.
 * @return Returns GPIOD_LINE_ACTIVE_STATE_HIGH or GPIOD_LINE_ACTIVE_STATE_LOW.
}
function gpiod_line_active_state(line : pgpiod_line) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read the GPIO line bias setting.
 * @param line GPIO line object.
 * @return Returns GPIOD_LINE_BIAS_PULL_UP, GPIOD_LINE_BIAS_PULL_DOWN,
 *         GPIOD_LINE_BIAS_DISABLE or GPIOD_LINE_BIAS_AS_IS.
}
function gpiod_line_bias(line : pgpiod_line) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Check if the line is currently in use.
 * @param line GPIO line object.
 * @return True if the line is in use, false otherwise.
 *
 * The user space can't know exactly why a line is busy. It may have been
 * requested by another process or hogged by the kernel. It only matters that
 * the line is used and we can't request it.
}
function gpiod_line_is_used(line : pgpiod_line) : cbool; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Check if the line is an open-drain GPIO.
 * @param line GPIO line object.
 * @return True if the line is an open-drain GPIO, false otherwise.
}
function gpiod_line_is_open_drain(line : pgpiod_line) : cbool; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Check if the line is an open-source GPIO.
 * @param line GPIO line object.
 * @return True if the line is an open-source GPIO, false otherwise.
}
function gpiod_line_is_open_source(line : pgpiod_line) : cbool; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 * there's no need to call this function in that case.
}
function gpiod_line_update(line : pgpiod_line) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 * it's released.
}
function gpiod_line_request(line : pgpiod_line;
                            config : pgpiod_line_request_config;
                            default_val : cint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Reserve a single line, set the direction to input.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @return 0 if the line was properly reserved, -1 on failure.
}
function gpiod_line_request_input(line : pgpiod_line;
                                  consumer : PAnsiChar) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Reserve a single line, set the direction to output.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param default_val Initial line value.
 * @return 0 if the line was properly reserved, -1 on failure.
}
function gpiod_line_request_output(line : pgpiod_line;
                                   consumer : PAnsiChar;
                                   default_val : cint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request rising edge event notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.
 }
function gpiod_line_request_rising_edge_events(line : pgpiod_line;
                                               consumer : PAnsiChar): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request falling edge event notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.
 }
function gpiod_line_request_falling_edge_events(line : pgpiod_line;
                                                consumer : PAnsiChar): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request both edge event notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.
 }
function gpiod_line_request_both_edges_events(line : pgpiod_line;
                                              consumer : PAnsiChar): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Reserve a single line, set the direction to input.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the line was properly reserved, -1 on failure.
}
function gpiod_line_request_input_flags(line : pgpiod_line;
                                        consumer : PAnsiChar;
                                        flags : cint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Reserve a single line, set the direction to output.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @param default_val Initial line value.
 * @return 0 if the line was properly reserved, -1 on failure.
}
function gpiod_line_request_output_flags(line : pgpiod_line;
                                         consumer : PAnsiChar;
                                         flags : cint;
				         default_val : cint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request rising edge event notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.
}
function gpiod_line_request_rising_edge_events_flags(line : pgpiod_line;
                                                     consumer : PAnsiChar;
                                                     flags : cint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request falling edge event notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.
}
function gpiod_line_request_falling_edge_events_flags(line : pgpiod_line;
                                                      consumer : PAnsiChar;
                                                      flags : cint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request all event type notifications on a single line.
 * @param line GPIO line object.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.
}
function gpiod_line_request_both_edges_events_flags(line : pgpiod_line;
                                                    consumer : PAnsiChar;
                                                    flags : cint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 * same gpiochip.
}
function gpiod_line_request_bulk(bulk : pgpiod_line_bulk;
                                 config : pgpiod_line_request_config;
                                 default_vals : pcint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Reserve a set of GPIO lines, set the direction to input.
 * @param bulk Set of GPIO lines to reserve.
 * @param consumer Name of the consumer.
 * @return 0 if the lines were properly reserved, -1 on failure.
}
function gpiod_line_request_bulk_input(bulk : pgpiod_line_bulk;
                                      consumer : PAnsichar): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Reserve a set of GPIO lines, set the direction to output.
 * @param bulk Set of GPIO lines to reserve.
 * @param consumer Name of the consumer.
 * @param default_vals Initial line values.
 * @return 0 if the lines were properly reserved, -1 on failure.
}
function gpiod_line_request_bulk_output(bulk : pgpiod_line_bulk;
                                        consumer : PAnsichar;
                                        default_vals : pcint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request rising edge event notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.
}
function gpiod_line_request_bulk_rising_edge_events(
                                        bulk : pgpiod_line_bulk;
                                        consumer : PAnsichar): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request falling edge event notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.
}
function gpiod_line_request_bulk_falling_edge_events(
                                        bulk : pgpiod_line_bulk;
                                        consumer : PAnsichar): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request all event type notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @return 0 if the operation succeeds, -1 on failure.
}
function gpiod_line_request_bulk_both_edges_events(bulk : pgpiod_line_bulk;
                                                   consumer : PAnsichar): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Reserve a set of GPIO lines, set the direction to input.
 * @param bulk Set of GPIO lines to reserve.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the lines were properly reserved, -1 on failure.
}
function gpiod_line_request_bulk_input_flags(bulk : pgpiod_line_bulk;
                                             consumer : PAnsichar;
                                             flags : cint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Reserve a set of GPIO lines, set the direction to output.
 * @param bulk Set of GPIO lines to reserve.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @param default_vals Initial line values.
 * @return 0 if the lines were properly reserved, -1 on failure.
}
function gpiod_line_request_bulk_output_flags(bulk : pgpiod_line_bulk;
                                              consumer : PAnsichar;
                                              flags : cint;
                                              default_vals : pcint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request rising edge event notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.
}
function gpiod_line_request_bulk_rising_edge_events_flags(
                                              bulk : pgpiod_line_bulk;
                                              consumer : PAnsichar;
                                              flags : cint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request falling edge event notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.
}
function gpiod_line_request_bulk_falling_edge_events_flags(
                                              bulk : pgpiod_line_bulk;
                                              consumer : PAnsiChar;
                                              flags : cint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Request all event type notifications on a set of lines.
 * @param bulk Set of GPIO lines to request.
 * @param consumer Name of the consumer.
 * @param flags Additional request flags.
 * @return 0 if the operation succeeds, -1 on failure.
}
function gpiod_line_request_bulk_both_edges_events_flags(
                                              bulk : pgpiod_line_bulk;
                                              consumer : PAnsiChar;
                                              flags : cint): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read current value of a single GPIO line.
 * @param line GPIO line object.
 * @return 0 or 1 if the operation succeeds. On error this routine returns -1
 *         and sets the last error number.
}
function gpiod_line_get_value(line : pgpiod_line) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read current values of a set of GPIO lines.
 * @param bulk Set of GPIO lines to reserve.
 * @param values An array big enough to hold line_bulk->num_lines values.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * If succeeds, this routine fills the values array with a set of values in
 * the same order, the lines are added to line_bulk. If the lines were not
 * previously requested together, the behavior is undefined.
}
function gpiod_line_get_value_bulk(bulk : pgpiod_line_bulk;
                                   values : Pcint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Set the value of a single GPIO line.
 * @param line GPIO line object.
 * @param value New value.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
}
function gpiod_line_set_value(line : pgpiod_line;
                              value : cint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Set the values of a set of GPIO lines.
 * @param bulk Set of GPIO lines to reserve.
 * @param values An array holding line_bulk->num_lines new values for lines.
 *               A NULL pointer is interpreted as a logical low for all lines.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * If the lines were not previously requested together, the behavior is
 * undefined.
}
function gpiod_line_set_value_bulk(bulk : pgpiod_line_bulk;
                        values : Pcint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 *         returns -1 and sets the last error number.
}
function gpiod_line_set_config(line : pgpiod_line;
                               direction : cint;
                   flags : cint;
                               value : cint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 * undefined.
}
function gpiod_line_set_config_bulk(bulk : pgpiod_line_bulk;
                             direction : cint;
                        flags : cint;
                                    values : Pcint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}


{
 * @brief Update the configuration flags of a single GPIO line.
 * @param line GPIO line object.
 * @param flags Replacement flags.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
}
function gpiod_line_set_flags(line : pgpiod_line;
                              flags : cint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Update the configuration flags of a set of GPIO lines.
 * @param bulk Set of GPIO lines.
 * @param flags Replacement flags.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * If the lines were not previously requested together, the behavior is
 * undefined.
}
function gpiod_line_set_flags_bulk(bulk : pgpiod_line_bulk;
                       flags : cint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Set the direction of a single GPIO line to input.
 * @param line GPIO line object.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
}
function gpiod_line_set_direction_input(line : pgpiod_line) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Set the direction of a set of GPIO lines to input.
 * @param bulk Set of GPIO lines.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
 *
 * If the lines were not previously requested together, the behavior is
 * undefined.
}
function gpiod_line_set_direction_input_bulk(bulk : pgpiod_line_bulk) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Set the direction of a single GPIO line to output.
 * @param line GPIO line object.
 * @param value The logical value output on the line.
 * @return 0 is the operation succeeds. In case of an error this routine
 *         returns -1 and sets the last error number.
}
function gpiod_line_set_direction_output(line : pgpiod_line;
                         value : cint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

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
 * undefined.
}
function gpiod_line_set_direction_output_bulk(bulk : pgpiod_line_bulk;
                          values : Pcint) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}


{
 * @brief Wait for an event on a single line.
 * @param line GPIO line object.
 * @param timeout Wait time limit.
 * @return 0 if wait timed out, -1 if an error occurred, 1 if an event
 *         occurred.
 }
function gpiod_line_event_wait(line : pgpiod_line;
                               timeout : Ptimespec): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
* @brief Wait for events on a set of lines.
* @param bulk Set of GPIO lines to monitor.
* @param timeout Wait time limit.
* @param event_bulk Bulk object in which to store the line handles on which
*                   events occurred. Can be NULL.
* @return 0 if wait timed out, -1 if an error occurred, 1 if at least one
*         event occurred.
 }
function gpiod_line_event_wait_bulk(line : pgpiod_line_bulk;
                                    timeout : Ptimespec;
                                    event_bulk : pgpiod_line_bulk): cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read next pending event from the GPIO line.
 * @param line GPIO line object.
 * @param event Buffer to which the event data will be copied.
 * @return 0 if the event was read correctly, -1 on error.
 * @note This function will block if no event was queued for this line.
 }
function gpiod_line_event_read(line : pgpiod_line;
                               event : pgpiod_line_event) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Read up to a certain number of events from the GPIO line.
 * @param line GPIO line object.
 * @param events Buffer to which the event data will be copied. Must hold at
 *               least the amount of events specified in num_events.
 * @param num_events Specifies how many events can be stored in the buffer.
 * @return On success returns the number of events stored in the buffer, on
 *         failure -1 is returned.
}
function gpiod_line_event_read_multiple(line : pgpiod_line;
				        events : pgpiod_line_event;
				        num_events : Cardinal) : cint; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Release a previously reserved line.
 * @param line GPIO line object.
 }
procedure gpiod_line_release(line : pgpiod_line); cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Release a set of previously reserved lines.
 * @param bulk Set of GPIO lines to release.
 *
 * If the lines were not previously requested together, the behavior is
 * undefined.
 }
procedure gpiod_line_release_bulk(bulk : pgpiod_line_bulk); cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Check if the calling user has ownership of this line.
 * @param line GPIO line object.
 * @return True if given line was requested, false otherwise.
}
function gpiod_line_is_requested(line : pgpiod_line) : cbool; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Check if the calling user has neither requested ownership of this
 *        line nor configured any event notifications.
 * @param line GPIO line object.
 * @return True if given line is free, false otherwise.
}
function gpiod_line_is_free(line : pgpiod_line) : cbool; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

{
 * @brief Get the API version of the library as a human-readable string.
 * @return Human-readable string containing the library version.
 }
function gpiod_version_string() : PAnsiChar; cdecl; {$ifndef gpiod_stub_only} external GPIOLib; {$endif}

const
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

implementation

procedure gpiod_line_bulk_init(bulk : pgpiod_line_bulk); cdecl;
begin
  bulk^.num_lines := 0;
end;

procedure gpiod_line_bulk_add(bulk : pgpiod_line_bulk; line : pgpiod_line);
  cdecl;
begin
  bulk^.lines[bulk^.num_lines] := line;
  Inc(bulk^.num_lines);
end;

function gpiod_line_bulk_get_line(bulk : pgpiod_line_bulk; offset : Cardinal
  ) : pgpiod_line; cdecl;
begin
  Result := bulk^.lines[bulk^.num_lines];
end;

function gpiod_line_bulk_num_lines(bulk : pgpiod_line_bulk) : Cardinal; cdecl;
begin
  Result := bulk^.num_lines;
end;

{$ifdef gpiod_stub_only}

function gpiod_ctxless_get_value(device : PAnsiChar;
                                 offset : Cardinal;
                                 active_low : cbool;
                                 consumer : PAnsiChar): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_ctxless_get_value_ext(device : PAnsichar;
                                     offset : Cardinal;
                                     active_low : cbool;
                                     consumer : PAnsiChar;
                                     flags : cint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_ctxless_get_value_multiple(device : PAnsiChar;
  offsets : PCardinal; values : Pcint; num_lines : Cardinal;
  active_low : cbool; consumer : PAnsiChar) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_ctxless_get_value_multiple_ext(device : PAnsiChar;
  offsets : PCardinal; values : Pcint; num_lines : Cardinal;
  active_low : cbool; consumer : PAnsiChar; flags : cint) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_ctxless_set_value(device : PAnsiChar; offset : Cardinal;
  value : cint; active_low : cbool; consumer : PAnsiChar;
  cb : pgpiod_ctxless_set_value_cb; data : Pointer) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_ctxless_set_value_ext(device : PAnsiChar; offset : Cardinal;
  value : cint; active_low : cbool; consumer : PAnsiChar;
  cb : pgpiod_ctxless_set_value_cb; data : Pointer; flags : cint) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_ctxless_set_value_multiple(device : PAnsiChar;
  offsets : PCardinal; values : pcint; num_lines : Cardinal;
  active_low : cbool; consumer : PAnsiChar; cb : pgpiod_ctxless_set_value_cb;
  data : Pointer) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_ctxless_set_value_multiple_ext(device : PAnsiChar;
  offsets : PCardinal; values : pcint; num_lines : Cardinal;
  active_low : cbool; consumer : PAnsiChar; cb : pgpiod_ctxless_set_value_cb;
  data : Pointer; flags : cint) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_chip_open(path : PAnsiChar) : pgpiod_chip; cdecl;
begin
  Result := nil;
end;

function gpiod_chip_open_by_name(name : pansichar) : pgpiod_chip; cdecl;
begin
  Result := nil;
end;

function gpiod_chip_open_by_number(num : Cardinal) : pgpiod_chip; cdecl;
begin
  Result := nil;
end;

function gpiod_chip_open_by_label(alabel : PAnsiChar) : pgpiod_chip; cdecl;
begin
  Result := nil;
end;

function gpiod_chip_open_lookup(descr : PAnsiChar) : pgpiod_chip; cdecl;
begin
  Result := nil;
end;

function gpiod_chip_get_line(chip : pgpiod_chip; offset : Cardinal) : pgpiod_line; cdecl;
begin
  Result := nil;
end;

function gpiod_chip_get_lines(chip : pgpiod_chip; offsets : PCardinal;
  num_offsets : Cardinal; bulk : pgpiod_line_bulk) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_chip_get_all_lines(chip : pgpiod_chip; bulk : pgpiod_line_bulk
  ) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_chip_find_line(chip : pgpiod_chip; name : PAnsiChar
  ) : pgpiod_line; cdecl;
begin
  Result := nil;
end;

function gpiod_chip_find_lines(chip : pgpiod_chip; names : PPAnsiChar;
  bulk : pgpiod_line_bulk) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_offset(line : pgpiod_line) : Cardinal; cdecl;
begin
  Result := 0;
end;

function gpiod_line_name(line : pgpiod_line) : PAnsiChar; cdecl;
begin
  Result := nil;
end;

function gpiod_line_consumer(line : pgpiod_line) : PAnsiChar; cdecl;
begin
  Result := nil;
end;

function gpiod_line_direction(line : pgpiod_line) : cint; cdecl;
begin
  Result := 0;
end;

function gpiod_line_active_state(line : pgpiod_line) : cint; cdecl;
begin
  Result := 0;
end;

function gpiod_line_bias(line : pgpiod_line) : cint; cdecl;
begin
  Result := 0;
end;

function gpiod_line_is_used(line : pgpiod_line) : cbool; cdecl;
begin
  Result := false;
end;

function gpiod_line_is_open_drain(line : pgpiod_line) : cbool; cdecl;
begin
  Result := false;
end;

function gpiod_line_is_open_source(line : pgpiod_line) : cbool; cdecl;
begin
  Result := false;
end;

function gpiod_line_update(line : pgpiod_line) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request(line : pgpiod_line;
  config : pgpiod_line_request_config; default_val : cint) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_input(line : pgpiod_line; consumer : PAnsiChar
  ) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_output(line : pgpiod_line; consumer : PAnsiChar;
  default_val : cint) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_rising_edge_events(line : pgpiod_line;
                           consumer : PAnsiChar): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_falling_edge_events(line : pgpiod_line;
  consumer : PAnsiChar) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_both_edges_events(line : pgpiod_line;
                         consumer : PAnsiChar): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_input_flags(line : pgpiod_line;
                                        consumer : PAnsiChar;
                                        flags : cint): cint; cdecl;
begin
    Result := GPIOD_ERROR;
end;

function gpiod_line_request_output_flags(line : pgpiod_line;
                                         consumer : PAnsiChar;
                                         flags : cint;
				         default_val : cint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_rising_edge_events_flags(line : pgpiod_line;
                                                     consumer : PAnsiChar;
                                                     flags : cint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_falling_edge_events_flags(line : pgpiod_line;
                                                      consumer : PAnsiChar;
                                                      flags : cint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_both_edges_events_flags(line : pgpiod_line;
                                                    consumer : PAnsiChar;
                                                    flags : cint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk(bulk : pgpiod_line_bulk;
                                 config : gpiod_line_request_config;
                                 default_vals : pcint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk(bulk : pgpiod_line_bulk;
                                 config : pgpiod_line_request_config;
                                 default_vals : pcint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_input(bulk : pgpiod_line_bulk;
                                      consumer : PAnsichar): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_output(bulk : pgpiod_line_bulk;
                                        consumer : PAnsichar;
                                        default_vals : pcint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_rising_edge_events(
                                        bulk : pgpiod_line_bulk;
                                        consumer : PAnsichar): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_falling_edge_events(
                                        bulk : pgpiod_line_bulk;
                                        consumer : PAnsichar): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;


function gpiod_line_request_bulk_both_edges_events(bulk : pgpiod_line_bulk;
                                                   consumer : PAnsichar): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_input_flags(bulk : pgpiod_line_bulk;
                                             consumer : PAnsichar;
                                             flags : cint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_output_flags(bulk : pgpiod_line_bulk;
                                              consumer : PAnsichar;
                                              flags : cint;
                                              default_vals : pcint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_rising_edge_events_flags(
                                              bulk : pgpiod_line_bulk;
                                              consumer : PAnsichar;
                                              flags : cint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_falling_edge_events_flags(
                                              bulk : pgpiod_line_bulk;
                                              consumer : PAnsiChar;
                                              flags : cint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_request_bulk_both_edges_events_flags(
                                              bulk : pgpiod_line_bulk;
                                              consumer : PAnsiChar;
                                              flags : cint): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_get_value(line : pgpiod_line) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_get_value_bulk(bulk : pgpiod_line_bulk; values : Pcint
  ) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_set_value(line : pgpiod_line; value : cint) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_set_value_bulk(bulk : pgpiod_line_bulk; values : Pcint
  ) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_set_config(line : pgpiod_line; direction : cint;
  flags : cint; value : cint) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_set_config_bulk(bulk : pgpiod_line_bulk; direction : cint;
  flags : cint; values : Pcint) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_set_flags(line : pgpiod_line; flags : cint) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_set_flags_bulk(bulk : pgpiod_line_bulk; flags : cint
  ) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_set_direction_input(line : pgpiod_line) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_set_direction_input_bulk(bulk : pgpiod_line_bulk) : cint;
  cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_set_direction_output(line : pgpiod_line; value : cint
  ) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_set_direction_output_bulk(bulk : pgpiod_line_bulk;
  values : Pcint) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_event_wait(line : pgpiod_line;
                               timeout : Ptimespec): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_event_wait_bulk(line : pgpiod_line_bulk;
                                    timeout : Ptimespec;
                                    event_bulk : pgpiod_line_bulk): cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_event_read(line : pgpiod_line;
                               event : pgpiod_line_event) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

function gpiod_line_event_read_multiple(line : pgpiod_line;
				        events : pgpiod_line_event;
				        num_events : Cardinal) : cint; cdecl;
begin
  Result := GPIOD_ERROR;
end;

procedure gpiod_line_release(line : pgpiod_line); cdecl;
begin
  // Do nothing
end;

procedure gpiod_line_release_bulk(bulk : pgpiod_line_bulk); cdecl;
begin
  // Do nothing
end;

function gpiod_line_is_requested(line : pgpiod_line) : cbool; cdecl;
begin
  Result := false;
end;

function gpiod_line_is_free(line : pgpiod_line) : cbool; cdecl;
begin
  Result := false;
end;

procedure gpiod_chip_close(chip : pgpiod_chip); cdecl;
begin
  // Do nothing
end;

function gpiod_chip_name(chip : pgpiod_chip) : PAnsiChar; cdecl;
begin
  Result := nil;
end;

function gpiod_chip_label(chip : pgpiod_chip) : PAnsiChar; cdecl;
begin
  Result := nil;
end;

function gpiod_chip_num_lines(chip : pgpiod_chip) : Cardinal; cdecl;
begin
  Result := 0;
end;

function gpiod_version_string() : PAnsiChar; cdecl;
begin
  Result := nil;
end;

{$endif}

end.
