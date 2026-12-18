--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

package body uTUI.Implementation.ANSI_Parser is

   procedure Process_Initial
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   procedure Process_UTF8_Continuation
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   procedure Process_Escape
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

   procedure Process_CSI_Sequence
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token);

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

         --  when CSI_Sequence =>
         --     Process_CSI_Sequence (Self, Token);

         when UTF8_Continuation =>
            Process_UTF8_Continuation (Self, Token);
      end case;
   end Process;

   --------------------------
   -- Process_CSI_Sequence --
   --------------------------

   procedure Process_CSI_Sequence
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token) is
   begin
      if Token.Has_Code then
         case Token.Code is
            when others =>
               null;
               raise Program_Error with Token'Image;
         end case;
      end if;
   end Process_CSI_Sequence;

   --------------------
   -- Process_Escape --
   --------------------

   procedure Process_Escape
     (Self  : in out ANSI_Input_Parser;
      Token : uTUI.Terminal.Input_Token)
   is
      use type A0B.Types.Unsigned_32;

   begin
      if Token.Has_Code then
         case Token.Code is
            --  --  when LEFT_SQUARE_BRACKET =>
            --  --     Self.State := (Kind => CSI_Sequence);

            --  when others =>
            --     raise Program_Error with Token'Image;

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
                 (Kind => uTUI.Events.Char,
                  Char => Code_Point (Token.Code),
                  Alt  => True);
               Self.State := (Kind => Initial);

            when 16#4F# =>  --  LATIN CAPITAL LETTER O
               --  Single Shift Two (SS2) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind => uTUI.Events.Char,
                     Char => Code_Point (Token.Code),
                     Alt  => True);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#50# =>  --  LATIN CAPITAL LETTER P
               --  Device Control String (DCS) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind => uTUI.Events.Char,
                     Char => Code_Point (Token.Code),
                     Alt  => True);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#58# =>  --  LATIN CAPITAL LETTER X
               --  Start of SOS (Start of String) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind => uTUI.Events.Char,
                     Char => Code_Point (Token.Code),
                     Alt  => True);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#5B# =>  --  LEFT SQUARE BRACKET
               --  Control Sequence Introducer (CSI) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind => uTUI.Events.Char,
                     Char => Code_Point (Token.Code),
                     Alt  => True);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#5C# =>  --  REVERSE SOLIDUS
               --  Start of String Terminator (ST) sequence

               --  Discard a String Terminator (ST) sequence

               Self.State := (Kind => Initial);

            when 16#5D# =>  --  RIGHT SQUARE BRACKET
               --  Operating System Command (OSC) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind => uTUI.Events.Char,
                     Char => Code_Point (Token.Code),
                     Alt  => True);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#5E# =>  --  CIRCUMFLEX ACCENT
               --  Start of Privacy Message (PM) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind => uTUI.Events.Char,
                     Char => Code_Point (Token.Code),
                     Alt  => True);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#5F# =>  --  LOW LINE
               --  Start of Application Program Command (APC) sequence

               if Token.Timeout then
                  Self.Event :=
                    (Kind => uTUI.Events.Char,
                     Char => Code_Point (Token.Code),
                     Alt  => True);
                  Self.State := (Kind => Initial);

               else
                  raise Program_Error;
               end if;

            when 16#7F# =>  --  DELETE
               raise Program_Error;

            when 16#80# .. 16#BF# =>  --  UTF8 continuation bytes
               --  Emit key event, discard continuation byte

               Self.Event :=
                 (Kind => uTUI.Events.Key,
                  Key  => uTUI.Events.Escape,
                  Alt  => False);
               Self.State := (Kind => Initial);

            when 16#C0# .. 16#C1# =>  --  Overlong encoding
               --  Emit key event, discard overlong encoding

               Self.Event :=
                 (Kind => uTUI.Events.Key,
                  Key  => uTUI.Events.Escape,
                  Alt  => False);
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
                 (Kind => uTUI.Events.Key,
                  Key  => uTUI.Events.Escape,
                  Alt  => False);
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
            when 16#00# .. 16#17# =>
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
                    (Kind => uTUI.Events.Key,
                     Key  => uTUI.Events.Escape,
                     Alt  => False);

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
                 (Kind => uTUI.Events.Char,
                  Char => uTUI.Code_Point (Token.Code),
                  Alt  => False);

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
                       (Kind => uTUI.Events.Char,
                        Char => uTUI.Code_Point (Self.State.Code),
                        Alt  => Self.State.Alt);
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

end uTUI.Implementation.ANSI_Parser;