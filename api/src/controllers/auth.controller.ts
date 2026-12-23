import { Request, Response } from 'express';
import { supabase } from '../config/supabase';

export const register = async (req: Request, res: Response): Promise<void> => {
  const { email, password, phone } = req.body;

  try {
    const { data, error } = await supabase.auth.signUp({
      email,
      password,
      phone,
    });

    if (error) {
      res.status(400).json({ success: false, message: error.message });
      return;
    }

    // Optionally create a user record in 'users' table if not handled by triggers
    // For now, we rely on Supabase Auth.
    // If you need to store extra data:
    if (data.user) {
        const { error: dbError } = await supabase
            .from('users')
            .insert([
                { 
                    id: data.user.id, 
                    email: data.user.email,
                    // phone: phone || null // Supabase Auth handles phone if provided
                }
            ]);
        
        if (dbError) {
             console.error('Error creating user record:', dbError);
             // Note: Account is created in Auth, but DB record failed. 
             // You might want to handle this transactionally or just log it.
        }
    }

    res.status(201).json({
      success: true,
      message: 'Registration successful. Please check your email for verification.',
      data: { user: data.user, session: data.session },
    });
  } catch (err: any) {
    res.status(500).json({ success: false, message: err.message });
  }
};

export const login = async (req: Request, res: Response): Promise<void> => {
  const { email, password } = req.body;

  try {
    const { data, error } = await supabase.auth.signInWithPassword({
      email,
      password,
    });

    if (error) {
      res.status(401).json({ success: false, message: error.message });
      return;
    }

    res.status(200).json({
      success: true,
      message: 'Login successful',
      data: { user: data.user, session: data.session },
    });
  } catch (err: any) {
    res.status(500).json({ success: false, message: err.message });
  }
};
