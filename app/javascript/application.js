// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// document.addEventListener('DOMContentLoaded', () => {
//   // Auto-scroll to bottom of messages
//   const container = document.querySelector('.chatbox-display');
//   if (container) container.scrollTop = container.scrollHeight;

//   const textarea = document.querySelector('.chatbox-text-input textarea');
//   const inputContainer = document.querySelector('.chatbox-text-input');
//   const chatboxInput = document.querySelector('.chatbox-input');
  
//   if (!textarea) return;

//   function adjustHeight() {
//     // Reset height to auto to get proper scrollHeight
//     textarea.style.height = 'auto';
    
//     // Get the new height (capped at max)
//     let newHeight = Math.min(textarea.scrollHeight, 210);
    
//     // Set textarea height
//     textarea.style.height = newHeight + 'px';
    
//     // Adjust the container height (add padding)
//     let containerHeight = newHeight + 10; // 10px for padding
//     containerHeight = Math.min(containerHeight, 220);
//     containerHeight = Math.max(containerHeight, 60);
    
//     if (inputContainer) {
//       inputContainer.style.height = containerHeight + 'px';
//     }
    
//     if (chatboxInput) {
//       chatboxInput.style.height = containerHeight + 'px';
//     }
    
//     // Keep the chat display scrolled to bottom
//     if (container) {
//       container.scrollTop = container.scrollHeight;
//     }
//   }

//   textarea.addEventListener('input', function() {
//     adjustHeight();
//   });

//   // Initial adjustment
//   adjustHeight();
// });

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