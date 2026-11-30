import React from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import App from './App.jsx';
import { signIn } from './auth';
import './styles.css';

const root = createRoot(document.getElementById('root'));

signIn()
  .then(() => {
    root.render(
      <BrowserRouter basename="/logistics">
        <App />
      </BrowserRouter>
    );
  })
  .catch((err) => {
    console.error(err);
    root.render(<p className="fatal">Single sign-on is unavailable. Contact the ICT Service Desk on ext. 4400.</p>);
  });
