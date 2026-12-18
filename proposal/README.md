__PROJECT VAN PERNA LEVISON__
# Magic Maze

Het doel van het project is om een virtual single player versie van het bordspel Magic Maze te maken. Magic Maze is een 2-6 speler spel waarin samenwerking en tijdsdruk grote rollen spelen. Omdat samenwerking niet iets is wat in single player gedaan kan worden zijn er bepaalde extra features toe gevoegd om beide de tijdsdruk hoger te maken en de movement (waar de samenwerking in de fysieke versie van het spel om gaat) wat lastiger te maken. 

### Het Spel

In Magic Maze speel je met je vrienden een groep van 4 adventureres die 4 artifacts moeten stelen uit een museum. Het museum word opgebouwd uit een selectie aan kaarten (map delen) die aan het begin van het spel geschud worden, elke keer als door een deur gelopen word waar nog geen connectie aan is word er een nieuwe kaart getrokken en aan gelegd. Hierdoor ontstaat er elke keer dat er gespeeld word een nieuwe unieke map (randomly generated). 
Zodra de spelers alle 4 de artifacts hebben gevonden (en gepakt) gaat het alarm van het museum af en moetten de adventurers zo snel mogelijk het museum uit gaan (naar een exit die ook op de map ontdekt moet worden). 
De difficulty van het spel ontstaat door het feit dat tijdens dit alles de spelers niet met elkaar mogen praten en ieder een andere manier van beweging van alle 4 adventurers controleerd (NSWE, teleporteren, roltrappen en map discoveries). Hierdoor moet iedere speler erg goed opletten waar hij/zij een adventurer moet bewegen en moet iedereen constant multitasken.

### Hoe vertaalt dit naar een game?

Niet alle onderdelen van het fysieke bordspel kunnen goed vertaald worden naar een game. Hierom zijn voor extra difficulty guards toegevoed die periodically bewegen en een aantal hieronder beschreven dingen zijn verrandert.

- Er zal maar 1 adventurer zijn en dus maar 1 artifact om te stelen
- Alleen het map deel waar de speler op staat zal zichtbaar zijn elk moment (mogelijk een minimap die toggelable is als makkelijkere difficulty optie)
- Guard Allertness: hoe langer de speler in het museum blijft hoe groter de allertness van de guards zal zijn, als een bepaalde treshold word overschreden zal het allarm in het museum vervroegd af gaan waardoor de speler minder tijd heeft om de artifacts te stelen of zonder zijn/haar prijs het museum uit zal moetten. Elke keer als de speler gespot word door de guards zal er een spike zijn in hun allertness.


### Wat afbeeldingen uit het spel

__Start Scherm:__

![Start Scherm](Start_Screen.png)

__Settings:__

![Settings](Settings_Screen.png)

__In het Spel:__

![In het Spel](Guard_Spot.png)

__Steel het artifact:__

![Steel het artifact](Steal.png)

__Ontsnappen:__

![Ontsnappen](Escape.png)






### de screen cast
https://video.uva.nl/media/Programeer+Project+Perna+Levison+Screencast/0_8d61a2g3

# Instaleren en draaien van het spel

Het spel is volledig ge codeerd in godot en er is geen mogenlijkheid geweest om het te exporteren naar een standalone application. Hierom moet om het spel te runnen godot geinstalleerd worden. In godot kan de project file toegevoegd worden en de game word vervolgens gerund door de main scene te starten.


