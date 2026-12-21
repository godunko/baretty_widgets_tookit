--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

package body uTUI.Implementation.ANSI_Input_Parsers is

   procedure Process_Initial
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   procedure Process_UTF8_Continuation
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   procedure Process_Escape
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   procedure Process_CSI
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   procedure Process_CSI_Initial
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   procedure Process_CSI_Parameters
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   procedure Process_CSI_Ignore
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   procedure Process_CSI_Parameter_Digit
     (Self : in out ANSI_Input_Parser;
      Code : uTUI.Code_Unit)
     with Pre => Code in 16#30# .. 16#39#;

   procedure Process_CSI_Final
     (Self : in out ANSI_Input_Parser;
      Code : uTUI.Code_Unit)
     with Pre => Code in 16#40# .. 16#7E#;
   --  Process the final byte of a CSI sequence

   procedure Decode_CSI (Self : in out ANSI_Input_Parser);

   ----------------
   -- Decode_CSI --
   ----------------

   procedure Decode_CSI (Self : in out ANSI_Input_Parser) is
      Repeat_Count : Natural := 1;
      Modifiers    : uTUI.Events.Modifier_Set := [others => <>];
      Row          : uTUI.Row_Extent;
      Column       : uTUI.Column_Extent;

      function Decode_Repeat_Count_Modifiers return Boolean;
      --  Decode the repeat count and modifier keys from the CSI parameters
      --  for legacy key events.
      --
      --  @return `True` if parameters were successfully decoded, `False`
      --  otherwise.

      -----------------------------------
      -- Decode_Repeat_Count_Modifiers --
      -----------------------------------

      function Decode_Repeat_Count_Modifiers return Boolean is
         use type A0B.Types.Unsigned_32;

         Aux : A0B.Types.Unsigned_32;

      begin
         if Self.State.Last_Parameter > 2 then
            --  Up to 2 parameters are expected for legacy key events

            return False;
         end if;

         --  Decode first parameter: repeat count, default value is `1`

         Repeat_Count :=
           (if Self.State.Parameters (1).Default
            then 1
            else Natural'Min (8, Natural (Self.State.Parameters (1).Value)));

         --  Desocde second parameter: modifier keys, default value is empty
         --  set.

         if not Self.State.Parameters (2).Default then
            Aux :=
              A0B.Types.Unsigned_32 (Self.State.Parameters (2).Value) - 1;

            if (Aux and (not 2#1111#)) /= 0 then
               return False;
            end if;

            if (Aux and 2#0001#) /= 0 then
               Modifiers (uTUI.Events.Shift) := True;
            end if;

            if (Aux and 2#0010#) /= 0 then
               Modifiers (uTUI.Events.Alt) := True;
            end if;

            if (Aux and 2#0100#) /= 0 then
               Modifiers (uTUI.Events.Control) := True;
            end if;

            if (Aux and 2#1000#) /= 0 then
               Modifiers (uTUI.Events.Meta) := True;
            end if;
         end if;

         return True;
      end Decode_Repeat_Count_Modifiers;

   begin
      case Self.State.Final is
         when 16#41# =>  --  LATIN CAPITAL LETTER A
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers => Modifiers,
                  Key       => uTUI.Events.Key_Up);
            end if;

         when 16#42# =>  --  LATIN CAPITAL LETTER B
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers => Modifiers,
                  Key       => uTUI.Events.Key_Down);
            end if;

         when 16#43# =>  --  LATIN CAPITAL LETTER C
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers => Modifiers,
                  Key       => uTUI.Events.Key_Right);
            end if;

         when 16#44# =>  --  LATIN CAPITAL LETTER D
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers => Modifiers,
                  Key       => uTUI.Events.Key_Left);
            end if;

         when 16#45# =>  --  LATIN CAPITAL LETTER E
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers => Modifiers,
                  Key       => uTUI.Events.Key_Center);
            end if;

         when 16#46# =>  --  LATIN CAPITAL LETTER F
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers => Modifiers,
                  Key       => uTUI.Events.Key_End);
            end if;

         when 16#48# =>  --  LATIN CAPITAL LETTER H
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers => Modifiers,
                  Key       => uTUI.Events.Key_Home);
            end if;

         when 16#50# =>  --  LATIN CAPITAL LETTER P
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers => Modifiers,
                  Key       => uTUI.Events.Key_F1);
            end if;

         when 16#51# =>  --  LATIN CAPITAL LETTER Q
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers => Modifiers,
                  Key       => uTUI.Events.Key_F2);
            end if;

         when 16#52# =>  --  LATIN CAPITAL LETTER R
            if Self.CPR then
               --  Handling Active Position Report (CPR) sequence when enabled.

               Self.CPR := False;

               if Self.State.Last_Parameter > 2 then
                  --  Invalid CPR sequence, as Last_Parameter should not exceed
                  --  2.

                  return;
               end if;

               Row :=
                 Row_Extent
                   (if Self.State.Parameters (1).Default
                    then 1
                    else Self.State.Parameters (1).Value);
               Column :=
                 Column_Extent
                   (if Self.State.Parameters (2).Default
                    then 1
                    else Self.State.Parameters (2).Value);

               Self.Event :=
                 (Kind     => uTUI.Events.Response,
                  Response =>
                    (Kind   => uTUI.Events.CPR,
                     Row    => Row,
                     Column => Column));

            else
               if not Decode_Repeat_Count_Modifiers then
                  return;
               end if;

               if Repeat_Count /= 0 then
                  --  XXX Event repeating is not implemented yet

                  Self.Event :=
                    (Kind      => uTUI.Events.Key,
                     Modifiers => Modifiers,
                     Key       => uTUI.Events.Key_F3);
               end if;
            end if;

         when 16#53# =>  --  LATIN CAPITAL LETTER S
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers => Modifiers,
                  Key       => uTUI.Events.Key_F4);
            end if;

         when 16#5A# =>  --  LATIN CAPITAL LETTER Z
            if not Decode_Repeat_Count_Modifiers then
               return;
            end if;

            if Repeat_Count /= 0 then
               --  XXX Event repeating is not implemented yet

               --  `Backtab` key is represented as `Shift` + `Tab`.

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Modifiers =>
                    (Modifiers with delta uTUI.Events.Shift => True),
                  Key       => uTUI.Events.Key_Tab);
            end if;

         when others =>
            raise Program_Error;
      end case;
   end Decode_CSI;

   ---------------------------------------
   -- Enable_CPR_Active_Position_Report --
   ---------------------------------------

   procedure Enable_CPR_Active_Position_Report
     (Self : in out ANSI_Input_Parser) is
   begin
      Self.CPR := True;
   end Enable_CPR_Active_Position_Report;

   ---------------
   -- Get_Event --
   ---------------

   function Get_Event
     (Self : in out ANSI_Input_Parser) return uTUI.Events.Event is
   begin
      return Result : constant uTUI.Events.Event := Self.Event do
         Self.Event := (Kind => uTUI.Events.None);
      end return;
   end Get_Event;

   -------------
   -- Process --
   -------------

   procedure Process
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token) is
   begin
      case Self.State.Kind is
         when Initial =>
            Process_Initial (Self, Token);

         when Escape =>
            Process_Escape (Self, Token);

         when CSI =>
            Process_CSI (Self, Token);

         when UTF8_Continuation =>
            Process_UTF8_Continuation (Self, Token);
      end case;
   end Process;

   -----------------
   -- Process_CSI --
   -----------------

   procedure Process_CSI
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token) is
   begin
      case Self.State.State is
         when Initial =>
            Process_CSI_Initial (Self, Token);

         when Parameters =>
            Process_CSI_Parameters (Self, Token);

         when Ignore =>
            Process_CSI_Ignore (Self, Token);
      end case;
   end Process_CSI;

   -----------------------
   -- Process_CSI_Final --
   -----------------------

   procedure Process_CSI_Final
     (Self : in out ANSI_Input_Parser;
      Code : uTUI.Code_Unit) is
   begin
      Self.State.Final := Code;
      Decode_CSI (Self);
   end Process_CSI_Final;

   ------------------------
   -- Process_CSI_Ignore --
   ------------------------

   procedure Process_CSI_Ignore
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token) is
   begin
      if Token.Has_Code then
         case Token.Code is
            when 16#00# .. 16#17# =>
               raise Program_Error;

            when 16#18# =>  --  CANCEL
               raise Program_Error;

            when 16#19# =>
               raise Program_Error;

            when 16#1A# =>  --  SUBSTITUTE
               raise Program_Error;

            when 16#1B# =>  --  ESCAPE
               raise Program_Error;

            when 16#1C# .. 16#1F# =>
               raise Program_Error;

            when 16#20# .. 16#2F# =>  --  Intermediate byte in CSI sequences
               null;

            when 16#30# .. 16#3F# =>
               null;

            when 16#40# .. 16#7E# =>  --  Final byte in CSI sequences
               --  Reset the CSI state to discard the sequence.

               Self.State := (Kind => Initial);

            when 16#7F# =>  --  DELETE
               raise Program_Error;

            when 16#80# .. 16#FF# =>
               null;
         end case;
      end if;
   end Process_CSI_Ignore;

   -------------------------
   -- Process_CSI_Initial --
   -------------------------

   procedure Process_CSI_Initial
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token) is
   begin
      if Token.Has_Code then
         case Token.Code is
            when 16#00# .. 16#17# =>
               raise Program_Error;

            when 16#18# =>  --  CANCEL
               raise Program_Error;

            when 16#19# =>
               raise Program_Error;

            when 16#1A# =>  --  SUBSTITUTE
               raise Program_Error;

            when 16#1B# =>  --  ESCAPE
               raise Program_Error;

            when 16#1C# .. 16#1F# =>
               raise Program_Error;

            when 16#20# .. 16#2F# =>  --  Intermediate byte in CSI sequences
               raise Program_Error;

            when 16#30# .. 16#39# =>  --  Digit in CSI sequences
               Process_CSI_Parameter_Digit (Self, Token.Code);
               Self.State.State := Parameters;

            when 16#3A# .. 16#3F# =>
               raise Program_Error;

            when 16#40# .. 16#7E# =>  --  Final byte in CSI sequences
               Process_CSI_Final (Self, Token.Code);
               Self.State := (Kind => Initial);

            when 16#7F# =>  --  DELETE
               raise Program_Error;

            when 16#80# .. 16#FF# =>
               raise Program_Error;
         end case;
      end if;
   end Process_CSI_Initial;

   ---------------------------------
   -- Process_CSI_Parameter_Digit --
   ---------------------------------

   procedure Process_CSI_Parameter_Digit
     (Self : in out ANSI_Input_Parser;
      Code : uTUI.Code_Unit)
   is
      use type A0B.Types.Unsigned_24;

   begin
      if Self.State.Last_Parameter < Self.State.Parameters'First then
         --  Start of the first parameter

         Self.State.Last_Parameter := Self.State.Parameters'First;
      end if;

      if Self.State.Parameters (Self.State.Last_Parameter).Default then
         Self.State.Parameters (Self.State.Last_Parameter) :=
           (Default => False,
            Value   => A0B.Types.Unsigned_24 (Code) - 16#30#);

      elsif Self.State.Parameters (Self.State.Last_Parameter).Value
        <= Maximum_CSI_Parameter_Value / 10
      then
         --  Compute the new parameter value

         Self.State.Parameters (Self.State.Last_Parameter).Value :=
           @ * 10 + (A0B.Types.Unsigned_24 (Code) - 16#30#);

      else
         --  Saturate at the maximum allowed value

         Self.State.Parameters (Self.State.Last_Parameter).Value :=
           Maximum_CSI_Parameter_Value;
      end if;
   end Process_CSI_Parameter_Digit;

   ----------------------------
   -- Process_CSI_Parameters --
   ----------------------------

   procedure Process_CSI_Parameters
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token) is
   begin
      if Token.Has_Code then
         case Token.Code is
            when 16#00# .. 16#17# =>
               raise Program_Error;

            when 16#18# =>  --  CANCEL
               raise Program_Error;

            when 16#19# =>
               raise Program_Error;

            when 16#1A# =>  --  SUBSTITUTE
               raise Program_Error;

            when 16#1B# =>  --  ESCAPE
               raise Program_Error;

            when 16#1C# .. 16#1F# =>
               raise Program_Error;

            when 16#20# .. 16#2F# =>  --  Intermediate byte in CSI sequences
               raise Program_Error;

            when 16#30# .. 16#39# =>  --  Digit (0-9) in CSI sequences
               Process_CSI_Parameter_Digit (Self, Token.Code);

            when 16#3A# =>
               raise Program_Error;

            when 16#3B# =>
               if Self.State.Last_Parameter < Self.State.Parameters'Last then
                  Self.State.Last_Parameter := @ + 1;

               else
                  --  Maximum number of CSI parameters reached, ignore whole
                  --  sequence

                  Self.State.State := Ignore;
               end if;

            when 16#3C# .. 16#3F# =>
               raise Program_Error;

            when 16#40# .. 16#7E# =>  --  Final byte in CSI sequences
               Process_CSI_Final (Self, Token.Code);
               Self.State := (Kind => Initial);

            when 16#7F# =>  --  DELETE
               raise Program_Error;

            when 16#80# .. 16#FF# =>
               raise Program_Error;
         end case;
      end if;
   end Process_CSI_Parameters;

   --------------------
   -- Process_Escape --
   --------------------

   procedure Process_Escape
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token)
   is
      use type A0B.Types.Unsigned_32;
      use all type uTUI.Events.Modifier_Kind;

   begin
      if Token.Has_Code then
         case Token.Code is
            when 16#00# .. 16#17# =>
               raise Program_Error;

            when 16#18# =>  --  CANCEL
               raise Program_Error;

            when 16#19# =>
               raise Program_Error;

            when 16#1A# =>  --  SUBSTITUTE
               raise Program_Error;

            when 16#1B# =>  --  ESCAPE
               raise Program_Error;

            when 16#1C# .. 16#1F# =>
               raise Program_Error;

            when 16#20# .. 16#4E#
              | 16#51# .. 16#57#
              | 16#59# .. 16#5A#
              | 16#60# .. 16#7E#
            =>
               --  Printable ASCII characters, except for those handled
               --  explicitly below (O, P, X, [, \, ], ^, _).

               Self.Event :=
                 (Kind      => uTUI.Events.Char,
                  Char      => Code_Point (Token.Code),
                  Modifiers => [Alt => True, others => <>]);
               Self.State := (Kind => Initial);

            when 16#4F# =>  --  LATIN CAPITAL LETTER O
               --  Single Shift Two (SS2) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind      => uTUI.Events.Char,
                     Char      => Code_Point (Token.Code),
                     Modifiers => [Alt => True, others => <>]);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#50# =>  --  LATIN CAPITAL LETTER P
               --  Device Control String (DCS) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind      => uTUI.Events.Char,
                     Char      => Code_Point (Token.Code),
                     Modifiers => [Alt => True, others => <>]);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#58# =>  --  LATIN CAPITAL LETTER X
               --  Start of SOS (Start of String) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind      => uTUI.Events.Char,
                     Char      => Code_Point (Token.Code),
                     Modifiers => [Alt => True, others => <>]);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#5B# =>  --  LEFT SQUARE BRACKET
               --  Control Sequence Introducer (CSI) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind      => uTUI.Events.Char,
                     Char      => Code_Point (Token.Code),
                     Modifiers => [Alt => True, others => <>]);
                  Self.State := (Kind => Initial);

               else
                  Self.State := (Kind => CSI, others => <>);
               end if;

            when 16#5C# =>  --  REVERSE SOLIDUS
               --  Start of String Terminator (ST) sequence

               --  Discard a String Terminator (ST) sequence

               Self.State := (Kind => Initial);

            when 16#5D# =>  --  RIGHT SQUARE BRACKET
               --  Operating System Command (OSC) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind      => uTUI.Events.Char,
                     Char      => Code_Point (Token.Code),
                     Modifiers => [Alt => True, others => <>]);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#5E# =>  --  CIRCUMFLEX ACCENT
               --  Start of Privacy Message (PM) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind      => uTUI.Events.Char,
                     Char      => Code_Point (Token.Code),
                     Modifiers => [Alt => True, others => <>]);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#5F# =>  --  LOW LINE
               --  Start of Application Program Command (APC) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind      => uTUI.Events.Char,
                     Char      => Code_Point (Token.Code),
                     Modifiers => [Alt => True, others => <>]);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#7F# =>  --  DELETE
               raise Program_Error;

            when 16#80# .. 16#BF# =>  --  UTF8 continuation bytes
               --  Emit key event, discard continuation byte

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Key       => uTUI.Events.Key_Escape,
                  Modifiers => [others => <>]);
               Self.State := (Kind => Initial);

            when 16#C0# .. 16#C1# =>  --  Overlong encoding
               --  Emit key event, discard overlong encoding

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Key       => uTUI.Events.Key_Escape,
                  Modifiers => [others => <>]);
               Self.State := (Kind => Initial);

            when 16#C2# .. 16#DF# =>  --  Valid 2-byte sequence start
               Self.State :=
                 (Kind         => UTF8_Continuation,
                  Code         =>
                    A0B.Types.Unsigned_32 (Token.Code) and 16#1F#,
                  Minimum_Code => 16#80#,
                  Remaining    => 1,
                  Alt          => True);

            when 16#E0# .. 16#EF# =>  --  Valid 3-byte sequence start
               Self.State :=
                 (Kind         => UTF8_Continuation,
                  Code         =>
                    A0B.Types.Unsigned_32 (Token.Code) and 16#0F#,
                  Minimum_Code => 16#800#,
                  Remaining    => 2,
                  Alt          => True);

            when 16#F0# .. 16#F4# =>  --  Valid 4-byte sequence start
               Self.State :=
                 (Kind         => UTF8_Continuation,
                  Code         =>
                    A0B.Types.Unsigned_32 (Token.Code) and 16#07#,
                  Minimum_Code => 16#10000#,
                  Remaining    => 3,
                  Alt          => True);

            when 16#F5# .. 16#FF# =>  --  Invalid UTF-8 sequence start
               --  Emit key event, discard invalid UTF-8 sequence start

               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Key       => uTUI.Events.Key_Escape,
                  Modifiers => [others => <>]);
               Self.State := (Kind => Initial);
         end case;
      end if;
   end Process_Escape;

   ---------------------
   -- Process_Initial --
   ---------------------

   procedure Process_Initial
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token)
   is
      use type A0B.Types.Unsigned_32;

   begin
      if Token.Has_Code then
         case Token.Code is
            when 16#00# .. 16#08# =>
               raise Program_Error;

            when 16#09# =>  --  CHARACTER TABULATION
               Self.Event :=
                 (Kind      => uTUI.Events.Key,
                  Key       => uTUI.Events.Key_Tab,
                  Modifiers => [others => <>]);

            when 16#0A# .. 16#17# =>
               raise Program_Error;

            when 16#18# =>  --  CANCEL
               raise Program_Error;

            when 16#19# =>
               raise Program_Error;

            when 16#1A# =>  --  SUBSTITUTE
               raise Program_Error;

            when 16#1B# =>  --  ESCAPE
               if Token.Timeout then
                  Self.Event :=
                    (Kind      => uTUI.Events.Key,
                     Key       => uTUI.Events.Key_Escape,
                     Modifiers => [others => <>]);

               else
                  Self.State := (Kind => Escape);
               end if;

            when 16#1C# .. 16#1F# =>
               raise Program_Error;

            --  when ESCAPE =>
            --     if Token.Timeout then
            --        raise Program_Error;

            --     else
            --        --  Self.State := (Kind => Escape_Sequence);
            --        raise Program_Error;
            --     end if;

            when 16#20# .. 16#7E# =>  --  Printable ASCII characters
               Self.Event :=
                 (Kind      => uTUI.Events.Char,
                  Char      => uTUI.Code_Point (Token.Code),
                  Modifiers => [others => <>]);

            when 16#7F# =>  --  DELETE
               raise Program_Error;

            when 16#80# .. 16#BF# =>  --  UTF8 continuation bytes
               --  Discard continuation bytes

               null;

            when 16#C0# .. 16#C1# =>  --  Overlong encoding bytes
               --  Discard overlong encoding bytes

               null;

            when 16#C2# .. 16#DF# =>  --  Valid 2-byte sequence start
               Self.State :=
                 (Kind         => UTF8_Continuation,
                  Code         =>
                    A0B.Types.Unsigned_32 (Token.Code) and 16#1F#,
                  Minimum_Code => 16#80#,
                  Remaining    => 1,
                  Alt          => False);

            when 16#E0# .. 16#EF# =>  --  Valid 3-byte sequence start
               Self.State :=
                 (Kind         => UTF8_Continuation,
                  Code         =>
                    A0B.Types.Unsigned_32 (Token.Code) and 16#0F#,
                  Minimum_Code => 16#800#,
                  Remaining    => 2,
                  Alt          => False);

            when 16#F0# .. 16#F4# =>  --  Valid 4-byte sequence start
               Self.State :=
                 (Kind         => UTF8_Continuation,
                  Code         =>
                    A0B.Types.Unsigned_32 (Token.Code) and 16#07#,
                  Minimum_Code => 16#10000#,
                  Remaining    => 3,
                  Alt          => False);

            when 16#F5# .. 16#FF# =>  --  Invalid UTF8 lead bytes
               --  Discard invalid UTF8 lead bytes

               null;
         end case;
      end if;
   end Process_Initial;

   -------------------------------
   -- Process_UTF8_Continuation --
   -------------------------------

   procedure Process_UTF8_Continuation
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token)
   is
      use type A0B.Types.Unsigned_32;
      use all type uTUI.Events.Modifier_Kind;

   begin
      if Token.Has_Code then
         case Token.Code is
            when 16#00# .. 16#17# =>
               raise Program_Error;

            when 16#18# =>  --  CANCEL
               raise Program_Error;

            when 16#19# =>
               raise Program_Error;

            when 16#1A# =>  --  SUBSTITUTE
               raise Program_Error;

            when 16#1B# =>  --  ESCAPE
               --  if Token.Timeout then
               --     Self.Event :=
               --       (Kind => uTUI.Events.Key,
               --        Key  => uTUI.Events.Escape);
               --     Self.State := (Kind => Initial);

               --  else
               --     raise Program_Error;
               --  end if;
               raise Program_Error;

            when 16#1C# .. 16#1F# =>
               raise Program_Error;

            when 16#20# .. 16#7E# =>  --  Printable ASCII characters
               --  Abort UTF-8 sequence, reset state and reprocess byte

               Self.State := (Kind => Initial);
               Process (Self, Token);

            when 16#7F# =>  --  DELETE
               raise Program_Error;

            when 16#80# .. 16#BF# =>  --  UTF8 continuation bytes
               Self.State.Code :=
                 A0B.Types.Shift_Left (@, 6)
                   or (A0B.Types.Unsigned_32 (Token.Code) and 16#3F#);
               Self.State.Remaining := @ - 1;

               if Self.State.Remaining = 0 then
                  --  UTF-8 sequence complete, validate and emit character
                  --  event if valid

                  if Self.State.Code in Self.State.Minimum_Code .. 16#10FFFF#
                    and Self.State.Code not in 16#D800# .. 16#DFFF#
                  then
                     Self.Event :=
                       (Kind      => uTUI.Events.Char,
                        Char      => uTUI.Code_Point (Self.State.Code),
                        Modifiers => [Alt => Self.State.Alt, others => <>]);
                  end if;

                  --  Reset state

                  Self.State := (Kind => Initial);
               end if;

            when 16#C0# .. 16#C1# =>  --  Overlong encoding
               --  Abort UTF-8 sequence, reset state, and discard overlong
               --  encoding

               Self.State := (Kind => Initial);

            when 16#C2# .. 16#DF# =>  --  Valid 2-byte sequence start
               --  Abort UTF-8 sequence, prepare for new sequence

               Self.State :=
                 (Kind         => UTF8_Continuation,
                  Code         =>
                    A0B.Types.Unsigned_32 (Token.Code) and 16#1F#,
                  Minimum_Code => 16#80#,
                  Remaining    => 1,
                  Alt          => False);

            when 16#E0# .. 16#EF# =>  --  Valid 3-byte sequence start
               --  Abort UTF-8 sequence, prepare for new sequence

               Self.State :=
                 (Kind         => UTF8_Continuation,
                  Code         =>
                    A0B.Types.Unsigned_32 (Token.Code) and 16#0F#,
                  Minimum_Code => 16#800#,
                  Remaining    => 2,
                  Alt          => False);

            when 16#F0# .. 16#F4# =>  --  Valid 4-byte sequence start
               --  Abort UTF-8 sequence, prepare for new sequence

               Self.State :=
                 (Kind         => UTF8_Continuation,
                  Code         =>
                    A0B.Types.Unsigned_32 (Token.Code) and 16#07#,
                  Minimum_Code => 16#10000#,
                  Remaining    => 3,
                  Alt          => False);

            when 16#F5# .. 16#FF# =>  --  Invalid 4-byte sequence start
               --  Abort UTF-8 sequence, reset state, and discard invalid
               --  encoding

               Self.State := (Kind => Initial);
         end case;
      end if;
   end Process_UTF8_Continuation;

end uTUI.Implementation.ANSI_Input_Parsers;
