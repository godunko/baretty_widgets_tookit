--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

package body uTUI.Styles.ANSI is

   ESCAPE               : constant uTUI.Code_Unit := 16#1B#;  --  ESC
   SEMICOLON            : constant uTUI.Code_Unit := 16#3B#;  --  ';'
   LEFT_SQUARE_BRACKET  : constant uTUI.Code_Unit := 16#5B#;  --  '['
   LATIN_SMALL_LETTER_M : constant uTUI.Code_Unit := 16#6D#;  --  'm'

   type SGR_Code is range 0 .. 107;

   Foreground_Mapping : constant array (uTUI.Styles.Color_Value) of SGR_Code :=
     (Default        => 39,
      Black          => 30,
      Red            => 31,
      Green          => 32,
      Yellow         => 33,
      Blue           => 34,
      Magenta        => 35,
      Cyan           => 36,
      White          => 37,
      Bright_Black   => 90,
      Bright_Red     => 91,
      Bright_Green   => 92,
      Bright_Yellow  => 93,
      Bright_Blue    => 94,
      Bright_Magenta => 95,
      Bright_Cyan    => 96,
      Bright_White   => 97);

   Background_Mapping : constant array (uTUI.Styles.Color_Value) of SGR_Code :=
     (Default        => 49,
      Black          => 40,
      Red            => 41,
      Green          => 42,
      Yellow         => 43,
      Blue           => 44,
      Magenta        => 45,
      Cyan           => 46,
      White          => 47,
      Bright_Black   => 100,
      Bright_Red     => 101,
      Bright_Green   => 102,
      Bright_Yellow  => 103,
      Bright_Blue    => 104,
      Bright_Magenta => 105,
      Bright_Cyan    => 106,
      Bright_White   => 107);

   procedure Append
     (Item    : uTUI.Code_Unit;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out Natural);

   procedure Encode
     (Item            : SGR_Code;
      Encoded         : in out uTUI.Code_Unit_Array;
      Last            : in out Natural;
      Parameter_Added : in out Boolean);

   ------------
   -- Append --
   ------------

   procedure Append
     (Item    : uTUI.Code_Unit;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out Natural) is
   begin
      Last           := @ + 1;
      Encoded (Last) := Item;
   end Append;

   ------------
   -- Encode --
   ------------

   procedure Encode
     (Item            : SGR_Code;
      Encoded         : in out uTUI.Code_Unit_Array;
      Last            : in out Natural;
      Parameter_Added : in out Boolean)
   is
      use type A0B.Types.Unsigned_32;

      Aux : A0B.Types.Unsigned_32 := A0B.Types.Unsigned_32 (Item);

   begin
      if Parameter_Added then
         Append (SEMICOLON, Encoded, Last);

      else
         Parameter_Added := True;
      end if;

      if Aux >= 100 then
         Append
           (uTUI.Code_Unit (16#30# + (Aux / 100 mod 10)), Encoded, Last);
         Append
           (uTUI.Code_Unit (16#30# + (Aux / 10 mod 10)), Encoded, Last);
         Append (uTUI.Code_Unit (16#30# + (Aux mod 10)), Encoded, Last);

      elsif Aux >= 10 then
         Append
           (uTUI.Code_Unit (16#30# + (Aux / 10 mod 10)), Encoded, Last);
         Append (uTUI.Code_Unit (16#30# + (Aux mod 10)), Encoded, Last);

      else
         Append (uTUI.Code_Unit (16#30# + (Aux mod 10)), Encoded, Last);
      end if;
   end Encode;

   ------------
   -- Encode --
   ------------

   procedure Encode
     (Style   : uTUI.Styles.Cell_Style;
      Encoded : out uTUI.Code_Unit_Array;
      Last    : out Natural)
   is
      Parameter_Added : Boolean := False;

   begin
      Last := Encoded'First - 1;

      Append (ESCAPE, Encoded, Last);
      Append (LEFT_SQUARE_BRACKET, Encoded, Last);

      Encode (0, Encoded, Last, Parameter_Added);

      if Style.Bold = Enabled then
         Encode (1, Encoded, Last, Parameter_Added);
      end if;

      if Style.Dim = Enabled then
         Encode (2, Encoded, Last, Parameter_Added);
      end if;

      if Style.Italic = Enabled then
         Encode (3, Encoded, Last, Parameter_Added);
      end if;

      case Style.Underline is
         when Not_Underlined =>
            null;

         when Single =>
            Encode (4, Encoded, Last, Parameter_Added);

         when Double =>
            Encode (21, Encoded, Last, Parameter_Added);
      end case;

      case Style.Blink is
         when Steady =>
            null;

         when Slowly =>
            Encode (5, Encoded, Last, Parameter_Added);

         when Rapidly =>
            Encode (6, Encoded, Last, Parameter_Added);
      end case;

      if Style.Inverse = Enabled then
         Encode (7, Encoded, Last, Parameter_Added);
      end if;

      if Style.Hidden = Enabled then
         Encode (8, Encoded, Last, Parameter_Added);
      end if;

      if Style.Strikethrough = Enabled then
         Encode (9, Encoded, Last, Parameter_Added);
      end if;

      Encode
        (Foreground_Mapping (Style.Foreground),
         Encoded,
         Last,
         Parameter_Added);
      Encode
        (Background_Mapping (Style.Background),
         Encoded,
         Last,
         Parameter_Added);

      Append (LATIN_SMALL_LETTER_M, Encoded, Last);
   end Encode;

   ------------
   -- Encode --
   ------------

   procedure Encode
     (Active  : uTUI.Styles.Cell_Style;
      Style   : uTUI.Styles.Cell_Style;
      Encoded : out uTUI.Code_Unit_Array;
      Last    : out Natural)
   is
      Parameter_Added : Boolean := False;
      Intensity_Reset : Boolean := False;
      --  Whether the intensity has been reset during encoding with 22 code.

   begin
      Last := Encoded'First - 1;

      if Active = Style then
         return;
      end if;

      Append (ESCAPE, Encoded, Last);
      Append (LEFT_SQUARE_BRACKET, Encoded, Last);

      if (Active.Bold = Enabled and Style.Bold = Disabled)
        or (Active.Dim = Enabled and Style.Dim = Disabled)
      then
         Encode (22, Encoded, Last, Parameter_Added);
         Intensity_Reset := True;
      end if;

      if Style.Bold = Enabled and (Active.Bold = Disabled or Intensity_Reset)
      then
         Encode (1, Encoded, Last, Parameter_Added);
      end if;

      if Style.Dim = Enabled and (Active.Dim = Disabled or Intensity_Reset)
      then
         Encode (2, Encoded, Last, Parameter_Added);
      end if;

      if Style.Italic /= Active.Italic then
         if Style.Italic = Enabled then
            Encode (3, Encoded, Last, Parameter_Added);

         else
            Encode (23, Encoded, Last, Parameter_Added);
         end if;
      end if;

      if Style.Underline /= Active.Underline then
         case Style.Underline is
            when Not_Underlined =>
               Encode (24, Encoded, Last, Parameter_Added);

            when Single =>
               Encode (4, Encoded, Last, Parameter_Added);

            when Double =>
               Encode (21, Encoded, Last, Parameter_Added);
         end case;
      end if;

      if Style.Blink /= Active.Blink then
         case Style.Blink is
            when Steady =>
               Encode (25, Encoded, Last, Parameter_Added);

            when Slowly =>
               Encode (5, Encoded, Last, Parameter_Added);

            when Rapidly =>
               Encode (6, Encoded, Last, Parameter_Added);
         end case;
      end if;

      if Style.Inverse /= Active.Inverse then
         if Style.Inverse = Enabled then
            Encode (7, Encoded, Last, Parameter_Added);

         else
            Encode (27, Encoded, Last, Parameter_Added);
         end if;
      end if;

      if Style.Hidden /= Active.Hidden then
         if Style.Hidden = Enabled then
            Encode (8, Encoded, Last, Parameter_Added);

         else
            Encode (28, Encoded, Last, Parameter_Added);
         end if;
      end if;

      if Style.Strikethrough /= Active.Strikethrough then
         if Style.Strikethrough = Enabled then
            Encode (9, Encoded, Last, Parameter_Added);

         else
            Encode (29, Encoded, Last, Parameter_Added);
         end if;
      end if;

      if Style.Foreground /= Active.Foreground then
         Encode
           (Foreground_Mapping (Style.Foreground),
            Encoded,
            Last,
            Parameter_Added);
      end if;

      if Style.Background /= Active.Background then
         Encode
           (Background_Mapping (Style.Background),
            Encoded,
            Last,
            Parameter_Added);
      end if;

      Append (LATIN_SMALL_LETTER_M, Encoded, Last);
   end Encode;

end uTUI.Styles.ANSI;