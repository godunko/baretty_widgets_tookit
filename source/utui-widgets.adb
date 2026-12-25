--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with uTUI.Styles;

pragma Warnings (Off, "unit ""uTUI.Widgets.Containers"" is not referenced");
--  XXX GNAT FSF 16: suppress warning about unused unit, this unit is necessary
--  for type conversions involving `Container_Access`.
with uTUI.Widgets.Containers;

package body uTUI.Widgets is

   -------------------------
   -- Dispatch_Code_Point --
   -------------------------

   function Dispatch_Code_Point
     (Self       : in out Widget'Class;
      Code_Point : uTUI.Code_Point) return Boolean
   is
      Focus : constant Widget_Access := Self.Focus;

   begin
      if Focus = null then
         return Self.On_Code_Point_Target (Code_Point);
      end if;

      if Dispatch_Code_Point (Focus.all, Code_Point) then
         return True;
      end if;

      return False;
   end Dispatch_Code_Point;

   ------------------
   -- Dispatch_Key --
   ------------------

   function Dispatch_Key
     (Self      : in out Widget'Class;
      Key       : uTUI.Events.Key_Kind;
      Modifiers : uTUI.Events.Modifier_Set) return Boolean
   is
      Focus : constant Widget_Access := Self.Focus;

   begin
      if Focus = null then
         return Self.On_Key_Target (Key, Modifiers);
      end if;

      if Self.On_Key_Preview (Key, Modifiers) then
         return True;
      end if;

      if Dispatch_Key (Focus.all, Key, Modifiers) then
         return True;
      end if;

      return Self.On_Key_Bubble (Key, Modifiers);
   end Dispatch_Key;

   ----------
   -- Draw --
   ----------

   not overriding procedure Draw
     (Self   : in out Widget;
      Canvas : in out uTUI.Canvases.Canvas'Class) is
   begin
      Canvas.Fill
        ((Top    => 0,
          Right  => 0 + Self.Width,
          Bottom => 0 + Self.Height,
          Left   => 0),
         (Background => uTUI.Styles.Blue, others => <>));
   end Draw;

   ------------
   -- Parent --
   ------------

   function Parent (Self : Widget'Class) return uTUI.Types.Container_Access is
   begin
      return uTUI.Types.Container_Access (Self.Internal_Aggregation_Parent);
   end Parent;

   ----------------
   -- Query_Draw --
   ----------------

   not overriding procedure Query_Draw
     (Self   : in out Widget;
      Bounds : out uTUI.Rectangles.Rectangle) is
   begin
      Bounds := (others => <>);
   end Query_Draw;

   ------------
   -- Height --
   ------------

   --  function Height (Self : Widget'Class) return uTUI.Row_Extent is
   --  begin
   --     return Self.Bounds.Bottom - Self.Bounds.Top;
   --  end Height;

   -----------
   -- Width --
   -----------

   --  function Width (Self : Widget) return uTUI.Column_Extent is
   --  begin
   --     return Self.Bounds.Right - Self.Bounds.Left;
   --  end Width;

end uTUI.Widgets;