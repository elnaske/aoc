with Ada.Text_IO; use Ada.Text_IO;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Ada.Containers.Vectors;

procedure Part1 is
    File : File_Type;
    Line : Unbounded_String;

    package Tree_Map is new
	Ada.Containers.Vectors
	    (Index_Type => Positive,
	     Element_Type => Unbounded_String);

    type Tree_Coordinate is record
	Row : Natural;
	Col : Natural;
    end record;

    package Tree_Coordinates is new
	Ada.Containers.Vectors
	    (Index_Type => Positive,
	     Element_Type => Tree_Coordinate);

    Map : Tree_Map.Vector;
    Num_Rows, Num_Cols : Natural;

    Coords : Tree_Coordinates.Vector;
    Top_Left, Bottom_Right : Tree_Coordinate;

    Num_Squares : Natural;
begin
    Open(File, In_File, "input.txt");

    while not End_Of_File(File) loop
	Line := To_Unbounded_String(Get_Line(File));
	Map.Append(Line);
    end loop;

    Num_Rows := Natural(Map.Length);
    Num_Cols := Length(Map(1));

    -- Get coordinates for the trees
    for Row in 1 .. Num_Rows loop
	for Col in 1 .. Num_Cols loop
	    if To_String(Map(Row))(Col) = '#' then
		Coords.Append((Row => Row, Col => Col));
	    end if;
	end loop;
    end loop;

    -- Try to draw a diagonal line from the top left to the bottom right corner
    -- of the square, then check if the other corners exist.
    Num_Squares := 0;
    for I in Coords.First_Index .. Coords.Last_Index loop
	Top_Left := Coords(I);

	for J in I + 1 .. Coords.Last_Index loop
	    Bottom_Right := Coords(J);

	    -- A bit verbose but pretty much just checking that sides have the same
	    -- length and that the other corners exist
	    if Top_Left.Row < Bottom_Right.Row
	       and Top_Left.Col < Bottom_Right.Col
	       and (Bottom_Right.Row - Top_Left.Row) = (Bottom_Right.Col - Top_Left.Col)
	       and To_String(Map(Top_Left.Row))(Bottom_Right.Col) = '#'
	       and To_String(Map(Bottom_Right.Row))(Top_Left.Col) = '#'
	    then
		Num_Squares := Num_Squares + 1;
	    end if;
	end loop;
    end loop;

    Put_Line(Num_Squares'Image);

    Close(File);
end;
