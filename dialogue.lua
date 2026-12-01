
dialogues = {}

dialogues.npc1 = {

    -- 1. Introduction
    "Ah, there you are! I was beginning to think the new owner had gotten lost.",

    -- 2. The shop
    "Welcome to your shop! It isn't much to look at right now, but every great business starts somewhere.",

    -- 3. Ordering products
    "First things first. Press TAB to open the delivery catalogue. You can order products there, but watch your money!",

    -- 4. Deliveries
    "Deliveries take a little time to arrive. Keep an eye on the Pending Deliveries window to see what's on its way.",

    -- 5. Storage
    "Once your order arrives, head to the storage room. That's where all your lovely boxes will be waiting.",

    -- 6. Carrying boxes
    "Press E near a box to pick it up. Need to put it down? Press Q. Simple enough, even for an old man like me!",

    -- 7. Restocking
    "Bring the box back into the shop and press E near a suitable shelf to restock it. Empty shelves won't make us any money!",

    -- 8. Ending
    "Oh, and press V to manage your saves. That's everything for now! Spend wisely, keep those shelves full, and make me proud!"

}

dialogues.player = {

    -- 1. After carrying instructions
    "Alright, I've got the boxes. What do I do with them?",

    -- 2. Before the final advice
    "Sounds easy enough. Anything else I should know?"

}

-- The order in which the characters speak
dialogues.introOrder = {
    "npc",
    "npc",
    "npc",
    "npc",
    "npc",
    "npc",
    "player",
    "npc",
    "player",
    "npc"
}
