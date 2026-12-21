--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  This package provides an implementation of an ANSI input parser for
--  terminal input tokens.
--
--  Implementation doesn't use any dynamic memory allocation, and have some
--  limitations:
--    - Maximum number of CSI parameters is limited to 2
--    - Maximum value of CSI parameter is saturated to 9_999_999 (this range
--      fits all digits of decimal representation of Unicode code points)
--    - Maximum repeat count for key events is clamped to 8

pragma Ada_2022;
pragma Restrictions (No_Elaboration_Code);

with uTUI.Events;
with uTUI.Terminal;

package uTUI.Implementation.ANSI_Input_Parsers
  with Preelaborate
is

   type ANSI_Input_Parser is limited private;

   procedure Process
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   function Get_Event
     (Self : in out ANSI_Input_Parser) return uTUI.Events.Event;

   procedure Enable_CPR_Active_Position_Report
     (Self : in out ANSI_Input_Parser);
   --  Configure the parser to expect an Active Position Report (CPR) from the
   --  terminal. Otherwise, the parser interprets a CPR sequence as a key
   --  event. This expectation is cleared once the report is received.
   --
   --  Some terminals can send unsolicited CPR sequences at any time. These
   --  sequences conflict with key events. Heuristics could improve their
   --  detection, but none are implemented yet.

private

   Maximum_CSI_Parameters      : constant := 2;
   Maximum_CSI_Parameter_Value : constant := 9_999_999;

   type State_Kind is
     (Initial,
      Escape,
      CSI,
      UTF8_Continuation);

   type CSI_State_Kind is (Initial, Parameters, Ignore);

   type CSI_Parameter (Default : Boolean := True) is record
      case Default is
         when True =>
            null;

         when False =>
            Value : A0B.Types.Unsigned_24 := 0;
            --  Value of the CSI parameter
      end case;
   end record with Size => 32;

   for CSI_Parameter use record
      Value   at 0 range 0 .. 23;
      Default at 0 range 31 .. 31;
   end record;

   type CSI_Parameter_Array is array (Positive range <>) of CSI_Parameter;

   type State_Record (Kind : State_Kind := Initial) is record
      case Kind is
         when Initial =>
            null;

         when Escape =>
            null;

         when CSI =>
            State          : CSI_State_Kind := Initial;
            --  Current state within the CSI sequence
            Parameters     : CSI_Parameter_Array
                               (1 .. Maximum_CSI_Parameters) :=
              [others => (Default => True)];
            --  Decoded CSI parameters
            Last_Parameter : Natural        := 0;
            --  Index of the last decoded parameter
            Final          : Code_Unit      := 0;
            --  Final byte in CSI sequences

         when UTF8_Continuation =>
            Code         : A0B.Types.Unsigned_32;
            --  Accumulated code point
            Minimum_Code : A0B.Types.Unsigned_32;
            --  Minimum valid code point for this sequence
            Remaining    : Natural;
            --  Remaining bytes in the sequence
            Alt          : Boolean;
            --  Indicates if the Alt key is pressed
      end case;
   end record;

   type ANSI_Input_Parser is record
      State : State_Record      := (Kind => Initial);
      Event : uTUI.Events.Event := (Kind => uTUI.Events.None);
      CPR   : Boolean           := False;
      --  Indicates if the parser is expecting a CPR from the terminal
   end record;

end uTUI.Implementation.ANSI_Input_Parsers;
