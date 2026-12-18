--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

package uTUI.Events
  with Pure, No_Elaboration_Code_All
is

   type Event_Kind is (None, Char, Key);

   type Key_Kind is
     (Key_Escape,
      Key_Up,
      Key_Down,
      Key_Right,
      Key_Left,
      Key_Center,
      Key_End,
      Key_Home,
      Key_F1,
      Key_F2,
      Key_F3,
      Key_F4,
      Key_Backtab);

   type Modifier_Kind is (Shift, Alt, Control, Meta);

   type Modifier_Set is array (Modifier_Kind) of Boolean
     with Component_Size => 1, Size => 4, Default_Component_Value => False;

   type Event (Kind : Event_Kind := None) is record
      case Kind is
         when None =>
            null;

         when Char | Key =>
            Modifiers : Modifier_Set;

            case Kind is
               when Char =>
                  Char : uTUI.Code_Point;

               when Key =>
                  Key : Key_Kind;

               when others =>
                  null;
            end case;
      end case;
   end record;

end uTUI.Events;