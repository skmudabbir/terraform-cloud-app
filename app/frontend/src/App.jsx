
import React, { useEffect, useState } from 'react'
const API_BASE = import.meta.env.VITE_API_BASE || ''

export default function App() {
  const [books, setBooks] = useState([])
  const [form, setForm] = useState({ name: '', author: '', price: '' })
  const [status, setStatus] = useState('unknown')

  async function fetchHealth() {
    try {
      const res = await fetch(`${API_BASE}/api/healthz`)
      setStatus(res.ok ? 'ok' : 'error')
    } catch { setStatus('error') }
  }
  async function fetchBooks() {
    const res = await fetch(`${API_BASE}/api/books`)
    setBooks(await res.json())
  }
  useEffect(() => { fetchHealth(); fetchBooks() }, [])

  async function addBook(e) {
    e.preventDefault()
    if (!form.name || !form.author || !form.price) return
    const res = await fetch(`${API_BASE}/api/books`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ ...form, price: Number(form.price) })
    })
    if (res.ok) { setForm({ name:'', author:'', price:'' }); fetchBooks() } else { alert('Add failed') }
  }

  return (
    <div className="container">
      <header>
        <h1>BookApp</h1>
        <div className={`badge ${status}`}>Health: {status}</div>
      </header>
      <section className="card">
        <h2>Add a Book</h2>
        <form onSubmit={addBook} className="grid">
          <input placeholder="Name" value={form.name} onChange={e=>setForm({...form, name:e.target.value})}/>
          <input placeholder="Author" value={form.author} onChange={e=>setForm({...form, author:e.target.value})}/>
          <input placeholder="Price" type="number" step="0.01" value={form.price} onChange={e=>setForm({...form, price:e.target.value})}/>
          <button type="submit">Add</button>
        </form>
      </section>
      <section className="card">
        <h2>Books</h2>
        <table><thead><tr><th>ID</th><th>Name</th><th>Author</th><th>Price</th><th>Created</th></tr></thead>
          <tbody>{books.map(b=>(<tr key={b.id}><td>{b.id}</td><td>{b.name}</td><td>{b.author}</td><td>${Number(b.price).toFixed(2)}</td><td>{new Date(b.created_at).toLocaleString()}</td></tr>))}</tbody>
        </table>
      </section>
      <section className="card">
        <h2>Test App</h2>
        <button onClick={fetchHealth}>Ping Health</button>
      </section>
    </div>
  )
}
