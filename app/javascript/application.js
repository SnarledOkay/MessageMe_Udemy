// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

document.addEventListener('turbo:load', initChatbox);
document.addEventListener('DOMContentLoaded', initChatbox);

function initChatbox() {
  // Auto-scroll to bottom of messages
  const container = document.querySelector('.chatbox-display');
  if (container) {
    container.scrollTop = container.scrollHeight;
  }

  const textarea = document.querySelector('.chatbox-text-input textarea');
  if (!textarea) return;

  function adjustTextareaHeight() {
    // Store current scroll position of chat display
    const wasAtBottom = container && 
      (container.scrollHeight - container.scrollTop - container.clientHeight) < 10;
    
    // Reset height to auto to get proper scrollHeight
    textarea.style.height = 'auto';
    
    // Calculate new height (capped at max)
    let newHeight = textarea.scrollHeight;
    const maxHeight = 210;
    const minHeight = 50;
    
    newHeight = Math.min(newHeight, maxHeight);
    newHeight = Math.max(newHeight, minHeight);
    
    // Set textarea height
    textarea.style.height = newHeight + 'px';
    
    // Adjust the parent input container
    const chatboxInput = document.querySelector('.chatbox-input');
    if (chatboxInput) {
      let inputHeight = newHeight + 10; // Add padding
      inputHeight = Math.min(inputHeight, 220);
      inputHeight = Math.max(inputHeight, 60);
      chatboxInput.style.height = inputHeight + 'px';
    }
    
    // Keep chat scrolled to bottom if user was there
    if (wasAtBottom && container) {
      container.scrollTop = container.scrollHeight;
    }
  }

  // Initial adjustment
  adjustTextareaHeight();
  
  // Add input event listener
  textarea.addEventListener('input', adjustTextareaHeight);
  
  // Also adjust on window resize (just in case)
  window.addEventListener('resize', adjustTextareaHeight);
}

document.addEventListener('DOMContentLoaded',() => {
  document.querySelectorAll('.member-selection-card').forEach(card =>{
    card.addEventListener('click', () => {
      const checkbox = card.querySelector('input[type="checkbox"]');
      checkbox.checked = !checkbox.checked;
      card.classList.toggle('selected', checkbox.checked)
    });
  });
});

// document.addEventListener('DOMContentLoaded',() => {
//   document.getElementById('add-member-form')
// })

window.openAddMemberForm = function() {
  document.getElementById('add-member-form').classList.add('show');
  document.getElementById('add-member-backdrop').classList.add('show');
};

window.closeAddMemberForm = function(){
  document.getElementById('add-member-form').classList.remove('show');
  document.getElementById('add-member-backdrop').classList.remove('show');
};

window.openChatroomCreationForm = function() {
  document.getElementById('chatroom-creation-form').classList.add('show');
  document.getElementById('create-chatroom-backdrop').classList.add('show');
}

window.closeChatroomCreationForm = function() {
  document.getElementById('chatroom-creation-form').classList.remove('show');
  document.getElementById('create-chatroom-backdrop').classList.remove('show');
}