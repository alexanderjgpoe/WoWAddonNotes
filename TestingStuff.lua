------------------------------------------------------------------------
-- Main frame creation
------------------------------------------------------------------------
-- This is what everything will be anchored to. This is basically the main box that holds everything. somethingDifferent can be renamed to anything desired.
local somethingDifferent = CreateFrame("Frame", "TestingStuff", UIParent, "BasicFrameTemplateWithInset")
somethingDifferent:SetSize(380, 300) -- (width, height)
somethingDifferent:SetPoint("LEFT") -- Position on screen ("LEFT", "TOPLEFT", "BOTTOMlEFT", "CENTER", "TOP", "BOTTOM", "RIGHT", "TOPRIGHT", "BOTTOMRIGHT").
somethingDifferent:Show() -- Show() or Hide() the addon.
somethingDifferent:SetMovable(true)
somethingDifferent:EnableMouse(true) -- Allows the frame to be clicked.
somethingDifferent:RegisterForDrag("LeftButton") -- When the frame is clicked with the left button, it becomes moveable.
somethingDifferent:SetScript("OnDragStart", somethingDifferent.StartMoving) -- Blizzard API call for a start moving function.
somethingDifferent:SetScript("OnDragStop", somethingDifferent.StopMovingOrSizing) -- Blizzard API call for a stop moving function.

-- Title overlay
somethingDifferent.title = somethingDifferent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
somethingDifferent.title:SetPoint("TOP", somethingDifferent, "TOP", 0, -5) -- (Position, which frame, position, x offset, y offset)
somethingDifferent.title:SetText("TestingStuff") -- Text to be overlayed
------------------------------------------------------------------------

------------------------------------------------------------------------
-- Basic button
------------------------------------------------------------------------
local function CreateAButton(text, point, relativeFrame, relativePoint, offsetX, offsetY, onClickFunction) -- Function that takes some information and then creates a button. See OKButton below (line 44).
    local genericButton = CreateFrame("Button", nil, relativeFrame, "GameMenuButtonTemplate") -- Blizzard API call to create a new frame. The first variable is "Button" which tells the API what kind of frame is being created.
    genericButton:SetSize(80, 30) -- (width, height)
    genericButton:SetPoint(point, relativeFrame, relativePoint, offsetX, offsetY) -- (Position, anchored point, position, x offset, y offset) gets the offsets from OKButton or any button you wish to create
    genericButton:SetText(text) -- Text displayed on the button gets the text from OKButton or any button you choose to create
    genericButton:SetScript("OnClick", onClickFunction) -- Calls a function when clicked. This is what the button actually does.
    return genericButton
end

-- Executed when the button is clicked.
local function sayOK()
    print("OK") -- Prints "OK" in the chat window
    return
end

local function sayCancel()
    print("Cancel") -- Prints "Cancel" in the chat window
    return
end

-- Uses the CreateAButton function to create the button on the frame. 
-- Passes the information needed to the CreateAButton function.
-- CreateAButton is the function we used to create the physical button. Here we are reusing the same function twice to create two different buttons. 
-- Note how the information in parenthesis matches with what is being asked for by CreateAButton() on line 24.
local OKButton = CreateAButton("OK", "BOTTOM", somethingDifferent, "BOTTOM", 0, 10, sayOK)
local cancelButton = CreateAButton("Cancel", "BOTTOM", somethingDifferent, "BOTTOM", 0, 10, sayCancel)
        
-- Starts with the button hidden until the addon needs it.
-- Useful for addons with multiple tabs so that each tab can have different buttons. When a tab is clicked, the tab should change the value to Show().
OKButton:Hide()
cancelButton:Hide()

------------------------------------------------------------------------
-- Create tabs
------------------------------------------------------------------------
local function Tab_OnClick(self) -- What happens when tabs are clicked
    PanelTemplates_SetTab(self:GetParent(), self:GetID()) -- Blizzard API functionality. Tab template provided by Blizzard. 

    -- Creates the tab first
    local scrollChild = somethingDifferent.scrollFrame:GetScrollChild() -- Sets a "Child" frame that inherits attributes from the "Parent" which is the main frame. This is scrollable.
    if (scrollChild) then
        scrollChild:Hide()
    end

    -- Shows the content of the tab
    somethingDifferent.scrollFrame:SetScrollChild(self.content)
    self.content:Show() -- Shows the content of the tab when this tab is open.

    OKButton:Hide() -- Does not need to be hidden twice (Line 53). This is just an example.
    cancelButton:Hide()

    if self:GetID() == 1 then -- Tab 1
        OKButton:Show() -- Tab 1 has an "OK" button.
    elseif self:GetID() == 2 then -- Tab 2
        cancelButton:Show() -- Tab 2 has a "Cancel" button.
    end

end

-- All of the tab content
local function SetTabs(frame, numTabs, ...)
    frame.numTabs = numTabs -- numTabs must be specified for Blizzard API

    local contents = {} -- Stores the contents of each tab
    local frameName = frame:GetName() -- Passes the name of the tab

    for i = 1, numTabs do -- From tab 1 to numTabs do this:

        local tab = CreateFrame("Button", frameName.."Tab"..i, frame, "PanelTabButtonTemplate") -- Creates a frame for the tab
        tab:SetID(i) -- Gives each tab an ID
        tab:SetText(select(i, ...)) -- Text on each tab. i is the tab ID and ... is the text
        tab:SetScript("OnClick", Tab_OnClick) -- What the tab does when clicked. This is where the buttons and content will be set to show and the previous tab's set to hidden.

        tab.content = CreateFrame("Frame", nil, scrollFrame)
        tab.content:SetSize(320, 400)
        tab.content:Hide()


        -- For testing purposes
        tab.content.bg = tab.content:CreateTexture(nil, "BACKGROUND") -- Creates a background texture
        tab.content.bg:SetAllPoints(true) -- Clears all points on the texture
        tab.content.bg:SetColorTexture(math.random(), math.random(), math.random(), 0.6) -- Makes the texture a random color

        table.insert(contents, tab.content) -- Table that stores the contents of each tab.

        if (i == 1) then
            tab:SetPoint("TOPLEFT", somethingDifferent, "BOTTOMLEFT", 5, 7)
        else
            tab:SetPoint("TOPLEFT", _G[frameName.."Tab"..(i-1)], "TOPRIGHT", 0, 0)
        end

    end

    Tab_OnClick(_G[frameName.."Tab1"]) -- Global reference for Blizzard API

    return unpack(contents) -- To retrieve information from the list we set.
end
------------------------------------------------------------------------


------------------------------------------------------------------------
-- Create a scroll bar
------------------------------------------------------------------------
-- Basically creates a viewport inside the frame it is anchored to and overlays a scroll bar on that viewport.
somethingDifferent.scrollFrame = CreateFrame("ScrollFrame", nil, somethingDifferent, "UIPanelScrollFrameTemplate")
somethingDifferent.scrollFrame:SetSize(320, 240) -- (width, height) of invisible box
somethingDifferent.scrollFrame:SetPoint("TOP", somethingDifferent, "TOP", 0, -30) -- (position, relative frame, position, x offset, y offset)

-- Frame that sits behind scroll frame and scrolls. Whatever moves above or below the bounds of the scrollFrame becomes invisible.
local scrollChild = CreateFrame("Frame")
scrollChild:SetSize(320, 1) -- (width, height) will grow dynamically with a function for example: scrollChild:SetHeight(#lootItems * 50) 
scrollChild:SetPoint("TOP", somethingDifferent, "TOP")
somethingDifferent.scrollFrame:SetScrollChild(scrollChild) 

local content1, content2, content3 = SetTabs(somethingDifferent, 3, "Tab 1", "Tab 2", "Tab 3")

------------------------------------------------------------------------
-- Create Dropdown Menu
------------------------------------------------------------------------
local genericDropdown = CreateFrame("Frame", "GenericDropdown", content2, "UIDropDownMenuTemplate")
genericDropdown:SetPoint("TOP", content2, "TOP", 0, 0)

local function OnSelected(self, arg1, arg2, checked) 
    selectedOption = arg1
    UIDropDownMenu_SetText(genericDropdown, arg1)
end

local function InitializeDropdown(self, level, menuList)
    local info = UIDropDownMenu_CreateInfo()
    info.func = OnSelected
    
    info.text, info.arg1 = "Selection 1", "Selection 1"
    UIDropDownMenu_AddButton(info)
    
    info.text, info.arg1 = "Selection 2", "Selection 2"
    UIDropDownMenu_AddButton(info)
end

UIDropDownMenu_Initialize(genericDropdown, InitializeDropdown)
UIDropDownMenu_SetWidth(genericDropdown, 100)
UIDropDownMenu_SetText(genericDropdown, "Selection 1")
------------------------------------------------------------------------


local lootItems = {"axe", "cellphone", "computer", "mouse", "telephone", "bread", "sword", "watch", "wallet", "light", "cup"} -- Example table that holds a list of strings

content3:SetHeight(#lootItems * 50) -- Sets the height of the scrollChild to be slightly longer than the table

-- Places whatever is in the lootItems list onto the scrollChild. Note that this is different from a print() statement.
for i, item in ipairs(lootItems) do -- "For each bit of information in the table, do what is in this function and then move to the next bit of information until you reach the end."
    local itemText = content3:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    itemText:SetPoint("TOPLEFT", content3, "TOPLEFT", 10, -((i - 1) * 20)) -- Adjusts position anchored to the scrollChild so that the text scrolls
    itemText:SetText(item) -- Place the text onto the frame
end
------------------------------------------------------------------------
