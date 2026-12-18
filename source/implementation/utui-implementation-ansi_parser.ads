--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Restrictions (No_Elaboration_Code);

with uTUI.Events;
with uTUI.Terminal;

package uTUI.Implementation.ANSI_Parser
  with Preelaborate
is

   type ANSI_Input_Parser is limited private;

   procedure Process
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   function Get_Event
     (Self : in out ANSI_Input_Parser) return uTUI.Events.Event;

private

   type State_Kind is
     (Initial,
      Escape,
      --  CSI_Sequence,  --  Control Sequence Introducer
      UTF8_Continuation);

   type CSI_Parameters is array (Positive range <>) of A0B.Types.Unsigned_32;

   type State_Record (Kind : State_Kind := Initial) is record
      case Kind is
         when Initial =>
            null;

         when Escape =>
            null;

         --  when CSI_Sequence =>
         --     null;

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
   end record;

end uTUI.Implementation.ANSI_Parser;