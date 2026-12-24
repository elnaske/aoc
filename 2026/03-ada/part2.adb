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
    Top_Left, Top_Right, Bottom_Left, Bottom_Right : Tree_Coordinate;
    Row_Delta, Col_Delta : Natural;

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

    -- Instead of trying to draw a diagonal from coordinate I to coordinate J,
    -- we instead draw an edge from the top left corner (I) to the top right
    -- corner (J), then find the bottom two corners based on the distance
    -- between them.
    Num_Squares := 0;
    for I in Coords.First_Index .. Coords.Last_Index loop
	Top_Left := Coords(I);

	for J in I + 1 .. Coords.Last_Index loop
	    Top_Right := Coords(J);

	    -- Top left corner is on the same row as top right corner if the square is not
	    -- rotated, so we check for `<=`. For the columns, however, we have to check
	    -- for `<`. If we used `<=`, then the corners would be in the top and bottom
	    -- right, and we'd be counting some squares twice.
	    if Top_Left.Row <= Top_Right.Row
	       and Top_Left.Col < Top_Right.Col
	    then
		Row_Delta := Top_Right.Row - Top_Left.Row;
		Col_Delta := Top_Right.Col - Top_Left.Col;

		if Top_Left.Col > Row_Delta
		   and Top_Right.Row <= Num_Rows - Col_Delta
		then

		    Bottom_Left := (Row => Top_Left.Row + Col_Delta,
				    Col => Top_Left.Col - Row_Delta);
		    Bottom_Right := (Row => Top_Right.Row + Col_Delta,
				     Col => Top_Right.Col - Row_Delta);

		    if To_String(Map(Bottom_Left.Row))(Bottom_Left.Col) = '#'
		       and To_String(Map(Bottom_Right.Row))(Bottom_Right.Col) = '#'
		    then
			Num_Squares := Num_Squares + 1;
		    end if;
		end if;
	    end if;
	end loop;
    end loop;

    Put_Line(Num_Squares'Image);

    Close(File);
end;
