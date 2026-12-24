--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

package body uTUI.Strings is

   ----------------------------
   -- As_String_Literal_View --
   ----------------------------

   function As_String_Literal_View
     (Literal : Wide_Wide_String) return String_Literal_View is
   begin
      return String_Literal_View'(Data => Literal'Unrestricted_Access);
   end As_String_Literal_View;

   -------------
   -- Element --
   -------------

   function Element
     (Self     : String_Literal_View;
      Position : Cursor) return Code_Point is
   begin
      return Wide_Wide_Character'Pos (Self.Data (Position.Index));
   end Element;

   -----------
   -- First --
   -----------

   function First (Self : String_Literal_View) return Cursor is
   begin
      if Self.Data = null then
         return Cursor'(Index => 0);

      else
         return Cursor'(Index => Self.Data'First);
      end if;
   end First;

   -----------------
   -- Has_Element --
   -----------------

   function Has_Element
     (Self     : String_Literal_View;
      Position : Cursor) return Boolean is
   begin
      return Self.Data /= null and then Position.Index in Self.Data'Range;
   end Has_Element;

   ----------
   -- Next --
   ----------

   function Next
     (Self     : String_Literal_View with Unreferenced;
      Position : Cursor) return Cursor is
   begin
      return Cursor'(Index => Position.Index + 1);
   end Next;

end uTUI.Strings;