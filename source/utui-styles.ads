--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  This package defines styles for themes and terminal's cells.
--
--  Background and foreground colors set is limited to 16 fixed color values.

with A0B.Types;

package uTUI.Styles
  with Pure, No_Elaboration_Code_All
is

   type Boolean_Optional is (Disabled, Enabled, Inherited);

   subtype Boolean_Value is Boolean_Optional range Disabled .. Enabled;

   type Color_Optional is
     (Default,
      Black,
      Red,
      Green,
      Yellow,
      Blue,
      Magenta,
      Cyan,
      White,
      Bright_Black,
      Bright_Red,
      Bright_Green,
      Bright_Yellow,
      Bright_Blue,
      Bright_Magenta,
      Bright_Cyan,
      Bright_White,
      Inherited);

   subtype Color_Value is Color_Optional range Default .. Bright_White;

   type Underline_Optional is (Not_Underlined, Single, Double, Inherited);

   subtype Underline_Value is
     Underline_Optional range Not_Underlined .. Double;

   type Blink_Optional is (Steady, Slowly, Rapidly, Inherited);

   subtype Blink_Value is Blink_Optional range Steady .. Rapidly;

   type Style is record
      Bold           : Boolean_Optional     := Inherited;
      Dim            : Boolean_Optional     := Inherited;
      Italic         : Boolean_Optional     := Inherited;
      Underline      : Underline_Optional   := Inherited;
      Blink          : Blink_Optional       := Inherited;
      Inverse        : Boolean_Optional     := Inherited;
      Hidden         : Boolean_Optional     := Inherited;
      Strikethrough  : Boolean_Optional     := Inherited;
      Foreground     : Color_Optional       := Inherited;
      Background     : Color_Optional       := Inherited;
      Fill           : Code_Point'Base      := Code_Point'Base'Last;
      Reserved_47_47 : A0B.Types.Reserved_1 := A0B.Types.Zero;
   end record with Size => 48;

   for Style use record
      Fill           at 0 range 0 .. 20;
      Bold           at 0 range 21 .. 22;
      Dim            at 0 range 23 .. 24;
      Italic         at 0 range 25 .. 26;
      Underline      at 0 range 27 .. 28;
      Blink          at 0 range 29 .. 30;
      Inverse        at 0 range 31 .. 32;
      Hidden         at 0 range 33 .. 34;
      Strikethrough  at 0 range 35 .. 36;
      Foreground     at 0 range 37 .. 41;
      Background     at 0 range 42 .. 46;
      Reserved_47_47 at 0 range 47 .. 47;
   end record;

   type Cell_Style is record
      Bold           : Boolean_Value        := Disabled;
      Dim            : Boolean_Value        := Disabled;
      Italic         : Boolean_Value        := Disabled;
      Underline      : Underline_Value      := Not_Underlined;
      Blink          : Blink_Value          := Steady;
      Inverse        : Boolean_Value        := Disabled;
      Hidden         : Boolean_Value        := Disabled;
      Strikethrough  : Boolean_Value        := Disabled;
      Foreground     : Color_Value          := Default;
      Background     : Color_Value          := Default;
      Reserved_20_23 : A0B.Types.Reserved_4 := A0B.Types.Zero;
   end record with Size => 24;

   for Cell_Style use record
      Bold           at 0 range 0 .. 0;
      Dim            at 0 range 1 .. 1;
      Italic         at 0 range 2 .. 2;
      Underline      at 0 range 3 .. 4;
      Blink          at 0 range 5 .. 6;
      Inverse        at 0 range 7 .. 7;
      Hidden         at 0 range 8 .. 8;
      Strikethrough  at 0 range 9 .. 9;
      Foreground     at 0 range 10 .. 14;
      Background     at 0 range 15 .. 19;
      Reserved_20_23 at 0 range 20 .. 23;
   end record;

end uTUI.Styles;
