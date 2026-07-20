import { useState, useEffect, useCallback } from 'react';
import { supabase, Todo, TodoInsert, TodoUpdate } from '../lib/supabase';

export function useTodos() {
  const [todos, setTodos] = useState<Todo[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchTodos = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const { data, error: fetchError } = await supabase
        .from('todos')
        .select('*')
        .order('created_at', { ascending: false });

      if (fetchError) throw fetchError;
      setTodos(data || []);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to fetch todos');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchTodos();
  }, [fetchTodos]);

  const addTodo = async (todo: TodoInsert) => {
    const { data, error: insertError } = await supabase
      .from('todos')
      .insert(todo)
      .select()
      .single();

    if (insertError) throw insertError;
    if (data) setTodos((prev) => [data, ...prev]);
    return data;
  };

  const updateTodo = async (id: string, updates: TodoUpdate) => {
    const { data, error: updateError } = await supabase
      .from('todos')
      .update(updates)
      .eq('id', id)
      .select()
      .single();

    if (updateError) throw updateError;
    if (data) {
      setTodos((prev) =>
        prev.map((todo) => (todo.id === id ? data : todo))
      );
    }
    return data;
  };

  const deleteTodo = async (id: string) => {
    const { error: deleteError } = await supabase
      .from('todos')
      .delete()
      .eq('id', id);

    if (deleteError) throw deleteError;
    setTodos((prev) => prev.filter((todo) => todo.id !== id));
  };

  const toggleComplete = async (id: string, completed: boolean) => {
    return updateTodo(id, { completed: !completed });
  };

  return {
    todos,
    loading,
    error,
    addTodo,
    updateTodo,
    deleteTodo,
    toggleComplete,
    refetch: fetchTodos,
  };
}
