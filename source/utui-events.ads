--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

package uTUI.Events
  with Pure, No_Elaboration_Code_All
is

   type Event_Kind is (None, Char, Key);

   type Key_Kind is (Escape);

   type Event (Kind : Event_Kind := None) is record
      case Kind is
         when None =>
            null;

         when Char | Key =>
            Alt  : Boolean;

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