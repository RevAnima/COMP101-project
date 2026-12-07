/*
  Group Number: 3102
  Group Name: Retriver Dawgs
  Group Members: MARLEY, MCKAYLA, AMINA, ASHIRA, EDWARD
  
  Discription: This is a text based game where the player will be given a prompt and 3 choices
  each choice will result in a change to the following resouces; Grade, energy, and happiness,
  they must manage these 3 resouces as they go through a semster at umbc
  
  Features: This game will have small mini games for the player to go through depending on their choices 
            though none of them have been implemented yet.
  
  The numbers next to the texts just help identify what the index value is for quicker usage
*/

//Global variables

//Global start variables
float energy = 300;
float grade = 200;
float social = 300;
int i = 0; //indexing number for array access
int imageIndex = 0; //current image index
int curWeek = 1; //Current Week
int eventCnt = 1; //number questions answered for week change
int s = 0; //student designation
float resrouceDecrease = 0.05;

//images
String[] images = {"Dorm Image.png"/*0*/, "umbc_campus.png"/*1*/, "Lecture Hall image.png"/*2*/, "Dining hall image.png"/*3*/,"bedroom.jpg"/*4*/};
PImage[] background = new PImage[images.length];


//Event Text
String[] event = {"Good morning! Class starts at 10AM. Pick one!"/*event0*/,"at lecture what do you do now?"/*event1*/, 
                  "1st Class is over and you haven't eaten what now?"/*event2*/,"What do you want to eat"/*3*/, "Classes are done what now"/*event 4*/, "back in your dorm room what now"/*5*/,
                  /* commuter events*/"on campus pick what you want to do"/*6*/,"back at home, now what" /*7*/, };
String eventTxt = event[0];//holds the current event text for usage


//texts for location and choices
String[] locations = {"Dorm Room"/*0*/,"Home"/*1*/,"lecture hall"/*2*/,"Libaray"/*3*/,"Dining Hall"/*4*/,"Campus"/*5*/};
String locationLabel = locations[0];//holds the current location text for usage

String[] choiceA = {"go to class"/*0*/,"Talk to friends"/*1*/,"Get lunch"/*2*/,"Helathy food"/*3*/,"Go back to dorm"/*4*/, 
                    /*commuter student choice*/ "go to campus"/*"5"*/,"stay up late with firends"/*6: resident*/,"attend club"/*7*/,"do something fun"/*8*/, "skip class"/*9*/};                                                 
String[] choiceB = {"sleep in"/*0*/,"Take notes"/*1*/,"do homework"/*2*/,"Fast food"/*3*/,"attend club"/*4*/,
                  /*commuter student choice*/ "sleep in"/*5*/, "go to sleep"/*6: resident*/,"go home"/*7*/,"study late"/*8*/,"go to class"/*9*/};
String[] choiceC = {"skip class"/*0*/,"Watch Tiktok"/*1*/,"hangout with friends"/*2*/,"Snack"/*3*/,"study in library"/*4*/, 
                   /*commuter student choice*/"skip first class","study into the night"/*6: resident*/,"study on campus"/*7*/,"go to sleep"/*8*/,"hang out with friends"/*9*/};

//student type  
String[] studentType = {"commuter", "Resident"};

//booleans
boolean startScreen = true;
boolean stu_commuter;
boolean gameOver = false;


//buttons
Button choiceBtn1;
Button choiceBtn2;
Button choiceBtn3;
Button commuter;
Button onCampus;

//minigames
Maze campusWalk;

boolean inGame       = false;
boolean miniGameWin  = false;
boolean miniGameLoss = false;

float carX, carY;
boolean movingUp, movingDown, movingLeft, movingRight;
int obstacleCount = 5;
Obstacle[] obstacles = new Obstacle[5];



//games

void settings()
{
  fullScreen(); //sets the game screen width and height to take up the full screen of whatever device it is being used on
}

void setup()
{
  frameRate(30);//sets frameRate to 30 so that animation changes are more visible
  
  //setting up background images
   for (int i = 0; i < images.length; i++) {
    background[i] = loadImage(images[i]);
  }
  
  //creating the buttons for start screen
  commuter =  new Button(width/4,4*height/6,200,50,"Commuter");
  onCampus =  new Button(3*width/4,4*height/6,200,50,"On Campus");
  campusWalk = new Maze(width/2, height/2);
 
}
void draw()
{
 
  //only show game screen when start screen is false/gone after picking what type of student you are
  if(startScreen)
  {
    startScrn();
  }
  else if(inGame)             
  {
    miniCarGame();
  }
  else if(miniGameWin)       
  {
    displayMiniGameWin();
  }
  else if(miniGameLoss)       
  {
    displayMiniGameLoss();
  }
  else{
    background(180);
    backgroundImage();
    image(background[imageIndex], 0, 0, width, height);
    playerScrn();
    campusWalk.display(); 
    //text(eventCnt, 400,400);
    passSemester();
  }
}

void mousePressed()
{
    //checks if either commuter or on Campus was pick and removes the start screen
    if(startScreen)
    {
      studentType();
      return;//ensures that actions taken on the start don't overlap with the game screen 
    } 
    
      if(miniGameWin)
    {
      miniGameWin = false;
      return;
    }
    if(miniGameLoss)
    {
      miniGameLoss = false;
      inGame = true;
      resetCarGame();
      return;
    }
    if(inGame) return;
    
    if(stu_commuter == false)    
     {eventSetA();
   }
    if(stu_commuter == true)
    {eventSetB();
  }
  println("event: " + eventCnt);
    
}

void keyPressed()
{
 campusWalk.keyPressed();
 carMiniGameMovement();
}

void keyReleased()
{
  carMiniGameMovementRelease();
}



//----- MAIN FUNCTIONS ------

void startScrn() //creates the start screen along with buttons deciding whether the player is a commuter or resident on campus
{ 
  rectMode(CENTER);
  fill(255); //background color for start screen
  rect(width/2,height/2,width,height);
  
  textAlign(CENTER,CENTER);//ensures that when text is writen text is generated at the center of the screen
  textSize(50);
  fill(0);
  text("Choose your lifestyle", width/2, height/2);
  commuter.display();
  onCampus.display();
}

void playerScrn()
{
    player();
    drawEnergyBar();
    drawHappinessBar();
    drawGradeBar();
    drawTime();
    drawEventTxtBox();
    location();
    drawBtns();
    studentClass();
}


//location text box, this tells the players where they are at currently
void location()
{
  rectMode(CENTER);
  fill(255);
  rect(width/2,5*height/8,350,50,15);
  textAlign(CENTER,CENTER);//ensures that when text is writen text is generated at the center of the text box
  textSize(35);
  fill(0);
  text(locationLabel , width/2, 5*height/8);
}

void drawTime()
{
  //weekIncease();
  rectMode(CENTER);
  fill(255);
  rect(9*width/10,1*height/10,200,50,15);
  textAlign(CENTER,CENTER);//ensures that when text is writen text is generated at the center of the text box
  textSize(35);
  fill(0);
  text("week: " + curWeek , 9*width/10, 1*height/10);
}

void drawEnergyBar() //draws the Energy Resource bar, and has it decrease by a set amount over time
{
  rectMode(CORNER);
  fill(255);
  rect(25,25,400,50,50);
  fill(255,255,10);
  rect(25,25,energy,50,50);
  fill(0);
  textAlign(CENTER,CENTER);
  text("energy", 225,45);
  
  if(energy > 400)
  {
    energy = 350;
  }
   else if(energy > 0)
  {
    energy -= resrouceDecrease;
  }
  else if(energy < 0)
  {
    energy = 0;
  }
}

void drawHappinessBar() //draws the Happiness Resource bar 
{
  rectMode(CORNER);
  fill(255);
  rect(25,80,400,50,50);
  fill(0,255,0);
  rect(25,80,social,50,50);
  fill(0);
  textAlign(CENTER,CENTER);
  text("social", 225,105);
    if(social >= 0)
  {
    social -= resrouceDecrease;
  }
    else if(social > 400)
  {
    social = 400;
  }
  else if(social < 0)
  {
    social = 0;
  }
}

void drawGradeBar() //draws the Stress Resource bar
{
  rectMode(CORNER);
  fill(255);
  rect(25,135,400,50,50);
  fill(255,0,0);
  rect(25,135,grade,50,50);
  fill(0);
  textAlign(CENTER,CENTER);
  text("grade", 225,155);
  if(grade > 400)
  {
    social = 400;
  }
}

void player() //Player png
{
  fill(255);
  
  rect(1*width/4, height/2, 150,200);
  fill(0);
  textSize(25);
  textAlign(CENTER,CENTER);
  text("player", 1*width/4, height/2);
}


//----- EVENT AND BUTTON FUCTIONS --------
void drawEventTxtBox() // Main event text box
{
  rectMode(CENTER);
  fill(255);
  strokeWeight(2);
  rect(width/2,3*height/4, 475,200,35);
  fill(0);
  textSize(25);
  textAlign(CENTER,CENTER);
  text(eventTxt, width/2, 3*height/4);
}

void drawBtns()
{
  //these button creations are in the brawBtn function and not setup is so that it updats continuously for easier label changing
  choiceBtn1 = new Button(3*width/4,4*height/6,200,50,choiceA[i]);
  choiceBtn2 = new Button(3*width/4,9*height/12,200,50,choiceB[i]);
  choiceBtn3 = new Button(3*width/4,5*height/6,200,50,choiceC[i]);
  
  //makes the button appear
  choiceBtn1.display();
  choiceBtn2.display();
  choiceBtn3.display();
}

//------ RESROUCE VALUE -------

void gradeIncrease() // code for the grade value of students
{
  grade += 15;
}

void gradeDecrease() // code for the grade value of students
{
  grade -= 15;
}

void energyIncrease()//function for choices made that'll incresae energy
{
  energy += 15;
}

void energyDecrease()
{
  energy -= 15;
}

void hapinessIncrease()
{
  social -= 15;
}


// ---- STUDENT CLASSIFICATION ------

void studentType()
{
       if(commuter.isMouseOver())
      {
         startScreen = false;
         stu_commuter = true;
         s = 0;
         locationLabel = locations[1];
         i=5;
      }
      else if(onCampus.isMouseOver())
      {
        startScreen = false;
        stu_commuter = false;
        locationLabel = locations[0];
        s = 1;
      }
}

void studentClass()
{
  rectMode(CENTER);
  fill(255);
  rect(1*width/4,2*height/6,200,50, 8);
  textAlign(CENTER, CENTER);
  fill(0);
  textSize(28);
  text(studentType[s],1*width/4,2*height/6);

}


// ----- IMAGES -----

void backgroundImage()
{
  if(locationLabel.equals(locations[0]))
  {
    imageIndex = 0;
  }
   else if(locationLabel.equals(locations[1]))
  {
    imageIndex = 4;
  }
   else if(locationLabel.equals(locations[2]))
  {
    imageIndex = 2;
  }
   else if(locationLabel.equals(locations[4]))
  {
    imageIndex = 3;
  }
   else if(locationLabel.equals(locations[5]))
  {
    imageIndex = 1;
  }

}


//----- WIN/LOSE -----

void passSemester()
{
  if(!(energy > 0) || !(social>0))
  {
    fill(0);
    rect(width/2, height/2, width, height);
    fill(255);
    textAlign(CENTER,CENTER);
    text("You're burnt out, click anywhere to restart the semester", width/2, height/2);      
  }
  else if(curWeek > 7)
  {
    resrouceDecrease = 0;
    gameOver = true;
    fill(0);
    rect(width/2, height/2, width, height);
    fill(255);
    textAlign(CENTER,CENTER);
    text("you passed your sesmester, here are you're stats", width/2, height/2); 
    text("Engery level: " +int(energy), width/2, (height/2)-100); 
    text("Social level: " + int(social), width/2,(height/2)-150);
    text("Grade/gpa: " + grade/100, width/2, (height/2)-200); 
    
  }
}

void gameReset()
{
  if(gameOver == true)
  {
    gameOver = false;
    startScreen = true;
  }
  
}

//------ EVENTS -----

void eventSetA()
{
    if(eventTxt.equals(event[0]))
    {
      eventCnt++;
      println(eventCnt);
      event1();  
    }
    else if(eventTxt.equals(event[1]))
    {
      eventCnt++;
       event2();  
    }
    else if(eventTxt.equals(event[2]))
    {
      eventCnt++;
       event3();  
    }
    else if(eventTxt.equals(event[3]))
    {
      eventCnt++;
       event4();  
    }
    else if(eventTxt.equals(event[4]))
    {
      eventCnt++;
       event5();  
       println(event[6]);
    }
     else if(eventTxt.equals(event[5]))
    {
       eventCnt = 1;
       event6();
       curWeek++;
       
    }

}

void eventSetB()
{
     if(eventTxt.equals(event[0]))
    {
      eventCnt++;
      println(eventCnt);
      event1B();  
    }
    else if(eventTxt.equals(event[6]))
    {
      eventCnt++;
       event2B();  
    }
    else if(eventTxt.equals(event[1]))
    {
      eventCnt++;
       event2();  
    }
    else if(eventTxt.equals(event[2]))
    {
      eventCnt++;
       event3B();  
    }
    else if(eventTxt.equals(event[3]))
    {
      println("ME1");
      eventCnt++;
       event4B();  
    }
    else if(eventTxt.equals(event[4]))
    {
       eventCnt++;
       event5B();  
       println(event[6]);
    }
     else if(eventTxt.equals(event[7]))
    {
       eventCnt = 1;
       event6B();  
       curWeek++;
    }
}
void event1()//Dorm morning
{
  //go to class
  if(choiceBtn1.isMouseOver() && !campusWalk.isOpen()) //if choice 1 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
          i = 1;
          eventTxt = event[1];
          locationLabel = locations[2];
          campusWalk.open();
          energyDecrease();
          grade += 15;
      }
      //sleep in
        else if(choiceBtn2.isMouseOver())//if choice 2 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 2;
          eventTxt = event[2];
          locationLabel = locations[5];
          energyIncrease();
          grade -= 5;
      }
      //skip class
        else if(choiceBtn3.isMouseOver())//if choice 3 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 2;
          eventTxt = event[2];
          locationLabel = locations[5];
          energyDecrease();
          grade -= 5;
      }
}

//event 2 choice effects
void event2()//lecture/class
{
  //talk to friends
  if(choiceBtn1.isMouseOver())//if choice 1 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked"); 
           i = 2;
          eventTxt = event[2];
          locationLabel = locations[5];
          grade -= 5;
          social += 15;
          
      }
      //take notes
        else if(choiceBtn2.isMouseOver())//if choice 2 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 2;
          eventTxt = event[2];
          locationLabel = locations[5];
          grade += 35;
      }
      //watch tiktoks
        else if(choiceBtn3.isMouseOver())//if choice 3 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 2;
          eventTxt = event[2];
          locationLabel = locations[5];
          grade -= 10;
          
      }
}

//event 3 choice effects
void event3()//campus
{
  if(choiceBtn1.isMouseOver() && !campusWalk.isOpen())//if choice 1 is picked, event 1 and choices changes to new event and choices
      {
        //lunch btn
          println("Button clicked");
           i = 3;
          eventTxt = event[3];
          locationLabel = locations[4];
          campusWalk.open();
          energy -= 10;
      }
      //do homework
        else if(choiceBtn2.isMouseOver())//if choice 2 for event 3 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 4;
          eventTxt = event[4];
          locationLabel = locations[5];
          energy -= 15;
          social -= 10;
          grade += 15;
      }
      //hang out with frinds
        else if(choiceBtn3.isMouseOver())//if choice 3 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 4;
          eventTxt = event[4];
          locationLabel = locations[5];
          energy -= 25;
          social += 25;
      }
}

//event 4 choice effects
void event4()//Lunch
{
  //healthy
  if(choiceBtn1.isMouseOver())//if choice 1 is picked, event 4 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 4;
          eventTxt = event[4];
          locationLabel = locations[5];
          energy += 35;
      }
      //fast
        else if(choiceBtn2.isMouseOver())//if choice 2 is picked, event 4 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 4;
          eventTxt = event[4];
          locationLabel = locations[5];
          energy += 20;
      }
      //snack
        else if(choiceBtn3.isMouseOver())//if choice 3 is picked, event 4 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 4;
          eventTxt = event[4];
          locationLabel = locations[5];
          gradeIncrease();
          energy += 15;
      }
}


//event 5 choice effects
void event5()//after classes
{
  if(choiceBtn1.isMouseOver()) //go to dorm
      {
          println("Button clicked");
          i = 6;
          eventTxt = event[5];
          locationLabel = locations[0];
          energyDecrease();
          social -= 15;
      }
        else if(choiceBtn2.isMouseOver()) //attend club
      {
          println("Button clicked");
          i = 6;
          eventTxt = event[5];
          locationLabel = locations[0];
          social += 25;
          energyDecrease();
      }
        else if(choiceBtn3.isMouseOver()) //study in library
      {
          println("Button clicked");
          i = 6;
          eventTxt = event[5];
          locationLabel = locations[0];
          grade += 15;
          energyDecrease();
          social -= 10;
      }
}

void event6()//dorm night
{
  if(choiceBtn1.isMouseOver()) //stay up with friends
      {
          println("Button clicked"); 
          i = 0;
          eventTxt = event[0];
          locationLabel = locations[0];
          energy += 35;
          social += 15;
      }
        else if(choiceBtn2.isMouseOver()) // Go to sleep
      {
          println("Button clicked");
           i = 0;
          eventTxt = event[0];
          locationLabel = locations[0];
          energy += 55;
      }
        else if(choiceBtn3.isMouseOver()) //study into the night
      {
          println("Button clicked");
           i = 0;
          eventTxt = event[1];
          locationLabel = locations[0];
          energy += 35;
          grade += 15;
          }
}

void event1B() //home
{
     //go to campus
  if(choiceBtn1.isMouseOver())//if choice 1 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
          i = 9;
          eventTxt = event[6];
          locationLabel = locations[5];
          inGame = true;        
          resetCarGame();
          energy -= 15;
      }
      //sleep in
        else if(choiceBtn2.isMouseOver())//if choice 2 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 9;
          eventTxt = event[6];
          locationLabel = locations[5];
          energy += 25;
      }
      //skip class
        else if(choiceBtn3.isMouseOver())//if choice 3 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 9;
          eventTxt = event[6];
          locationLabel = locations[5];
          energy -= 15;
      }
}

void event2B() //getting to campus
{
     //skip class
  if(choiceBtn1.isMouseOver())//if choice 1 is picked, event 1 and choices changes to new event and choices
      {   //skip class
          println("Button clicked");
          i = 1;
          eventTxt = event[1];
          locationLabel = locations[2];
          energyDecrease();
      }
      //go class
        else if(choiceBtn2.isMouseOver() && !campusWalk.isOpen())//if choice 2 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 1;
          eventTxt = event[1];
          locationLabel = locations[2];
          energyDecrease();
          grade += 15;
          campusWalk.open();
      }
      //hang out with friends
        else if(choiceBtn3.isMouseOver())//if choice 3 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 1;
          eventTxt = event[1];
          locationLabel = locations[2];
          energyDecrease();
          grade -= 5;
      }
}

void event3B()//campus
{
  if(choiceBtn1.isMouseOver() && !campusWalk.isOpen())//if choice 1 is picked, event 1 and choices changes to new event and choices
      {
        //lunch btn
          println("Button clicked");
           i = 3;
          eventTxt = event[3];
          locationLabel = locations[4];
          campusWalk.open();
          energy += 35;
      }
      //do homework
        else if(choiceBtn2.isMouseOver())//if choice 2 for event 3 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 7;
          eventTxt = event[4];
          locationLabel = locations[5];
          energy -= 25;
          social -= 25;
          grade += 15;
      }
      //hang out with frinds
        else if(choiceBtn3.isMouseOver())//if choice 3 is picked, event 1 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 7;
          eventTxt = event[4];
          locationLabel = locations[5];
          energy -= 35;
          social += 25;
      }
}

void event4B()//lunch
{
  //eat healthy
  if(choiceBtn1.isMouseOver())//if choice 1 is picked, event 4 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 7;
          eventTxt = event[4];
          locationLabel = locations[5];
          energy += 35;
      }
      //eat fast
        else if(choiceBtn2.isMouseOver())//if choice 2 is picked, event 4 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 7;
          eventTxt = event[4];
          locationLabel = locations[5];
          energy += 20;
      }
      //eat snack
        else if(choiceBtn3.isMouseOver())//if choice 3 is picked, event 4 and choices changes to new event and choices
      {
          println("Button clicked");
           i = 7;
          eventTxt = event[4];
          locationLabel = locations[5];
          energy += 15;
      }
}

void event5B()//after classes
{
  if(choiceBtn1.isMouseOver()) //attend club
      {
          println("Button clicked");
           i = 8;
          eventTxt = event[7];
          locationLabel = locations[1];
          energyDecrease();
          social += 25;
      }
        else if(choiceBtn2.isMouseOver())//go home
      {
          println("Button clicked");
           i = 8;
          eventTxt = event[7];
          locationLabel = locations[1];
      }
        else if(choiceBtn3.isMouseOver())//study on campus
      {
          println("Button clicked");
           i = 8;
          eventTxt = event[7];
          locationLabel = locations[1];
          energyDecrease();
          social -= 10;
          gradeIncrease();
      }
}

void event6B()//home night
{
  if(choiceBtn1.isMouseOver()) // entertainment
      {
          println("Button clicked");
          i = 5;
          eventTxt = event[0];
          locationLabel = locations[1];
          energy += 25;
      }
        else if(choiceBtn2.isMouseOver()) //go to sleep
      {
          println("Button clicked");
           i = 5;
          eventTxt = event[0];
          locationLabel = locations[1];
          energy += 45;
      }
        else if(choiceBtn3.isMouseOver()) //study late into night
      {
          println("Button clicked");
           i = 5;
          eventTxt = event[0];
          locationLabel = locations[1];
          energy += 25;
      }
}





//----- MINI GAMES ----


// Commuter mimi Game 
void miniCarGame() {
  background(50, 150, 100);

  if (movingUp)    carY -= 5;
  if (movingDown)  carY += 5;
  if (movingLeft)  carX -= 5;
  if (movingRight) carX += 5;

  carX = constrain(carX, 25, width - 25);
  carY = constrain(carY, 50, height - 50);

  fill(255, 0, 0);
  rect(carX, carY, 50, 100);

  for (Obstacle obs : obstacles) {
    obs.move();
    obs.display();
    if (dist(carX, carY, obs.x, obs.y) < (25 + obs.size / 2)) {
      miniGameLoss = true;
      inGame       = false;
    }
  }

  if (carY <= 60) {
    miniGameWin = true;
    inGame      = false;
  }

}

void displayMiniGameWin() {
  background(0, 150, 0);
  fill(255);
  textSize(60);
  textAlign(CENTER, CENTER);
  text("You made it to campus!", width / 2, height / 2 - 40);
  textSize(24);
  text("Click anywhere to continue", width / 2, height / 2 + 40);
}

void displayMiniGameLoss() {
  background(0);
  fill(255);
  textSize(60);
  textAlign(CENTER, CENTER);
  text("You ran into traffic", width / 2, height / 2 - 40);
  textSize(24);
  text("Click anywhere to try the drive again", width / 2, height / 2 + 40);
}

void resetCarGame() {
  carX = width / 2;
  carY = height - 100;
  movingUp = movingDown = movingLeft = movingRight = false;

  for (int j = 0; j < obstacleCount; j++) {
    float spawnX = carX + random(-120, 120);
    spawnX = constrain(spawnX, 50, width - 50);
    obstacles[j] = new Obstacle(spawnX, random(-height, 0), 50);
  }
}

void carMiniGameMovement() {
  if (!inGame) return;
  if (keyCode == UP)    movingUp    = true;
  if (keyCode == DOWN)  movingDown  = true;
  if (keyCode == LEFT)  movingLeft  = true;
  if (keyCode == RIGHT) movingRight = true;
}

void carMiniGameMovementRelease() {
  if (keyCode == UP)    movingUp    = false;
  if (keyCode == DOWN)  movingDown  = false;
  if (keyCode == LEFT)  movingLeft  = false;
  if (keyCode == RIGHT) movingRight = false;
}

class Obstacle {
  float x, y, size;
  float speed = 7;

  Obstacle(float x, float y, float size) {
    this.x = x;
    this.y = y;
    this.size = size;
  }

  void move() {
    y += speed;
    if (x < carX - 5)       x += 1.5;
    else if (x > carX + 5)  x -= 1.5;

    if (y > height + size) {
      y = -size;
      x = carX + random(-120, 120);
      x = constrain(x, 50, width - 50);
    }
  }

  void display() {
    fill(0);
    rect(x, y, size, size);
  }
}
