Student 1: Remus
Student 2: Koen Andrea

# Benign Issues

for referencing sibling, child or parent nodes you can also use @export and create references in the inspector in stead of using @onready and creating the reference in code.

Some nodes I tend to reference a lot in my code but i never save them in a variable, which means i need to repeatidly get them. Technically this is not an issue but it could slow down my code and it is also not that neat.

If i dont use the _ready and _process functions i should just remove them

# Larger Issues

In my player and guard scenes I have a couple over functions which are really similar in their use and purpose, however I coded them differently for both and thus need to call them in very different ways. This creates unnecisary complications in my code and ...
I also named these functions differently which is just stupid.

The documentation of the code is generally done very well but in some cases i should also add what the purpose of a function is and/or where it will be called.

on some points i overwrite variables to use them in a different way, this i should not do
