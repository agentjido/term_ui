Code.require_file("checks/acceptance.exs", __DIR__)

[
  :jido,
  {:behavior,
   requirements: [
     "async worker exits stay out of handle_info",
     "message, send, timer, and clipboard commands take effect",
     "backend cleanup precedes application terminate"
   ]},
  TermUI.Plumbline.Acceptance
]
