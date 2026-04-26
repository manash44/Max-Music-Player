import React from 'react';

function App() {
  return (
    <div className="min-h-screen bg-gray-900 text-white flex flex-col">
      {/* Header */}
      <header className="px-6 py-4 flex items-center justify-between border-b border-gray-800">
        <h1 className="text-2xl font-bold bg-gradient-to-r from-purple-400 to-pink-600 bg-clip-text text-transparent">
          Resonance
        </h1>
        <nav className="flex space-x-6">
          <button className="text-gray-300 hover:text-white transition-colors duration-200">Library</button>
          <button className="text-gray-300 hover:text-white transition-colors duration-200">YouTube Stream</button>
          <button className="text-gray-300 hover:text-white transition-colors duration-200">Downloads</button>
        </nav>
      </header>

      {/* Main Content */}
      <main className="flex-1 p-8">
        <div className="max-w-7xl mx-auto text-center mt-20">
          <h2 className="text-5xl font-extrabold mb-6 tracking-tight">Your Music, United</h2>
          <p className="text-xl text-gray-400 max-w-2xl mx-auto mb-10">
            Play local files, stream from YouTube, and download high-quality audio all in one modern, unified interface.
          </p>
          <div className="flex justify-center space-x-4">
            <button className="px-8 py-3 bg-purple-600 hover:bg-purple-700 rounded-full font-semibold transition-all shadow-lg shadow-purple-500/30">
              Open Library
            </button>
            <button className="px-8 py-3 bg-gray-800 hover:bg-gray-700 rounded-full font-semibold transition-all">
              Connect YouTube
            </button>
          </div>
        </div>
      </main>

      {/* Player Bar Skeleton */}
      <footer className="h-24 bg-gray-950 border-t border-gray-800 flex items-center justify-between px-6">
        <div className="flex items-center space-x-4">
          <div className="w-14 h-14 bg-gray-800 rounded flex-shrink-0"></div>
          <div>
            <div className="font-medium">No Track Selected</div>
            <div className="text-sm text-gray-500">Unknown Artist</div>
          </div>
        </div>
        <div className="flex flex-col items-center flex-1 max-w-xl px-10">
          <div className="flex space-x-6 items-center mb-2">
            <button className="text-gray-400 hover:text-white">⏮</button>
            <button className="w-10 h-10 rounded-full bg-white text-black flex items-center justify-center hover:scale-105 transition-transform">
              ▶
            </button>
            <button className="text-gray-400 hover:text-white">⏭</button>
          </div>
          <div className="w-full h-1.5 bg-gray-800 rounded-full">
            <div className="w-0 h-full bg-white rounded-full"></div>
          </div>
        </div>
        <div className="w-48">
          {/* Volume etc. */}
        </div>
      </footer>
    </div>
  );
}

export default App;
