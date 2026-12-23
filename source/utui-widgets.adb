--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with uTUI.Styles;
with uTUI.Widgets.Containers;

package body uTUI.Widgets is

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

   function Parent (Self : Widget'Class) return Container_Access is
   begin
      return Container_Access (Self.Internal_Aggregation_Parent);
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